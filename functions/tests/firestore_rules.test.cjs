const fs = require('node:fs');
const path = require('node:path');
const { after, before, test } = require('node:test');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc } = require('firebase/firestore');

let environment;

before(async () => {
  environment = await initializeTestEnvironment({
    projectId: 'demo-smart-student-planner',
    firestore: {
      rules: fs.readFileSync(
        path.resolve(__dirname, '../../firestore.rules'),
        'utf8',
      ),
    },
  });
});

after(async () => {
  await environment.cleanup();
});

test('new learning data is restricted to its authenticated owner', async () => {
  const owner = environment.authenticatedContext('student-1').firestore();
  const otherUser = environment.authenticatedContext('student-2').firestore();
  const cardPath = 'users/student-1/flashcards/card-1';

  await assertSucceeds(
    setDoc(doc(owner, cardPath), {
      userId: 'student-1',
      subjectId: 'biology',
      question: 'What is a cell?',
      answer: 'The basic unit of life.',
    }),
  );
  await assertFails(getDoc(doc(otherUser, cardPath)));
  await assertFails(
    setDoc(doc(otherUser, 'users/student-1/quizzes/quiz-1'), {
      userId: 'student-1',
      title: 'Biology',
    }),
  );
  await assertFails(
    getDoc(doc(owner, 'ai_usage_limits/student-1')),
  );
});

test('conversation messages require an owner conversation and valid shape', async () => {
  const owner = environment.authenticatedContext('student-1').firestore();
  const otherUser = environment.authenticatedContext('student-2').firestore();
  const conversationPath =
    'users/student-1/assistant_conversations/conversation-1';
  const messagePath = `${conversationPath}/messages/message-1`;

  await assertSucceeds(
    setDoc(doc(owner, conversationPath), {
      userId: 'student-1',
      subjectId: 'biology',
      subjectName: 'Biology',
      title: 'Cell structure',
    }),
  );
  await assertSucceeds(
    setDoc(doc(owner, messagePath), {
      userId: 'student-1',
      role: 'user',
      content: 'Explain cell structure.',
    }),
  );
  await assertFails(getDoc(doc(otherUser, messagePath)));
  await assertFails(
    setDoc(doc(owner, `${conversationPath}/messages/bad-message`), {
      userId: 'student-1',
      role: 'system',
      content: 'not an allowed role',
    }),
  );
  await assertFails(
    setDoc(
      doc(
        owner,
        'users/student-1/assistant_conversations/missing/messages/message-2',
      ),
      {
        userId: 'student-1',
        role: 'assistant',
        content: 'No parent.',
      },
    ),
  );
});
