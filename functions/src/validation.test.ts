import assert from 'node:assert/strict';
import test from 'node:test';
import {
  extractGeminiText,
  parseAssistantRequest,
  parseFlashcards,
  parseQuizQuestions,
} from './validation';

test('assistant request validation rejects missing subject and oversized prompt', () => {
  assert.throws(() =>
    parseAssistantRequest({
      action: 'chat',
      subjectId: '',
      prompt: 'Explain this',
      languageCode: 'en',
    }),
  );
  assert.throws(() =>
    parseAssistantRequest({
      action: 'chat',
      subjectId: 'math',
      prompt: 'x'.repeat(4001),
      languageCode: 'en',
    }),
  );
  assert.throws(() =>
    parseAssistantRequest({
      action: 'generateQuiz',
      subjectId: 'math',
      languageCode: 'en',
    }),
  );
  assert.throws(() =>
    parseAssistantRequest({
      action: 'chat',
      subjectId: 'math',
      prompt: 'Follow up',
      languageCode: 'en',
      history: Array.from({ length: 13 }, () => ({
        role: 'user',
        content: 'Previous question',
      })),
    }),
  );
});

test('assistant request accepts bounded bilingual chat context', () => {
  const parsed = parseAssistantRequest({
    action: 'chat',
    subjectId: 'biology',
    prompt: 'Why is this important?',
    languageCode: 'ar',
    history: [{ role: 'assistant', content: 'An earlier explanation.' }],
  });
  assert.equal(parsed.languageCode, 'ar');
  assert.equal(parsed.history?.length, 1);
});

test('generated content is validated before it can be stored', () => {
  assert.deepEqual(
    parseFlashcards('{"flashcards":[{"question":"Q","answer":"A"}]}'),
    [{ question: 'Q', answer: 'A' }],
  );
  assert.throws(() =>
    parseQuizQuestions(
      '{"questions":[{"question":"Q","options":["A","B"],"correctOptionIndex":0,"explanation":""}]}',
    ),
  );
});

test('Gemini text extractor rejects blocked and empty responses', () => {
  assert.equal(
    extractGeminiText({
      candidates: [{ content: { parts: [{ text: 'Ready.' }] } }],
    }),
    'Ready.',
  );
  assert.throws(() =>
    extractGeminiText({
      candidates: [{ finishReason: 'SAFETY', content: { parts: [] } }],
    }),
  );
});
