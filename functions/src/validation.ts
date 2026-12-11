export type AssistantAction =
  | 'chat'
  | 'summarizeMaterial'
  | 'generateFlashcards'
  | 'generateQuiz';

export interface AssistantRequest {
  action: AssistantAction;
  subjectId: string;
  prompt?: string;
  materialId?: string;
  history?: Array<{ role: 'user' | 'assistant'; content: string }>;
  languageCode: 'ar' | 'en';
}

const actions = new Set<AssistantAction>([
  'chat',
  'summarizeMaterial',
  'generateFlashcards',
  'generateQuiz',
]);

export function parseAssistantRequest(value: unknown): AssistantRequest {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    throw new Error('invalid-request');
  }
  const data = value as Record<string, unknown>;
  if (
    typeof data.action !== 'string' ||
    !actions.has(data.action as AssistantAction) ||
    typeof data.subjectId !== 'string' ||
    data.subjectId.length === 0 ||
    data.subjectId.length > 128 ||
    (data.languageCode !== 'ar' && data.languageCode !== 'en')
  ) {
    throw new Error('invalid-request');
  }

  const action = data.action as AssistantAction;
  const prompt = data.prompt;
  if (
    action === 'chat' &&
    (typeof prompt !== 'string' ||
      prompt.trim().length === 0 ||
      prompt.length > 4000)
  ) {
    throw new Error('invalid-prompt');
  }
  if (
    ((action !== 'chat' || data.materialId !== undefined) &&
    (typeof data.materialId !== 'string' ||
      data.materialId.length === 0 ||
      data.materialId.length > 128))
  ) {
    throw new Error('invalid-material');
  }
  const rawHistory = data.history;
  if (
    rawHistory !== undefined &&
    (!Array.isArray(rawHistory) ||
      rawHistory.length > 12 ||
      !rawHistory.every(
        (message) =>
          message &&
          typeof message === 'object' &&
          ((message as { role?: unknown }).role === 'user' ||
            (message as { role?: unknown }).role === 'assistant') &&
          typeof (message as { content?: unknown }).content === 'string' &&
          (message as { content: string }).content.length <= 2000,
      ))
  ) {
    throw new Error('invalid-history');
  }
  return {
    action,
    subjectId: data.subjectId,
    prompt: typeof prompt === 'string' ? prompt.trim() : undefined,
    materialId:
      typeof data.materialId === 'string' ? data.materialId : undefined,
    history: Array.isArray(rawHistory)
      ? rawHistory.map((message) => ({
          role: (message as { role: 'user' | 'assistant' }).role,
          content: (message as { content: string }).content,
        }))
      : undefined,
    languageCode: data.languageCode,
  };
}

export function extractGeminiText(response: unknown): string {
  if (!response || typeof response !== 'object') {
    throw new Error('invalid-ai-response');
  }
  const candidates = (response as { candidates?: unknown }).candidates;
  if (!Array.isArray(candidates) || candidates.length === 0) {
    throw new Error('empty-ai-response');
  }
  const candidate = candidates[0] as {
    content?: { parts?: unknown };
    finishReason?: unknown;
  };
  if (candidate.finishReason === 'SAFETY') {
    throw new Error('blocked-ai-response');
  }
  const parts = candidate.content?.parts;
  const text = Array.isArray(parts)
    ? parts
        .map((part) =>
          part && typeof part === 'object' && 'text' in part
            ? String((part as { text: unknown }).text)
            : '',
        )
        .join('')
        .trim()
    : '';
  if (text.length === 0) throw new Error('empty-ai-response');
  return text;
}

export function parseFlashcards(text: string): Array<{
  question: string;
  answer: string;
}> {
  const value = JSON.parse(text) as unknown;
  if (!value || typeof value !== 'object' || !('flashcards' in value)) {
    throw new Error('invalid-flashcard-response');
  }
  const cards = (value as { flashcards: unknown }).flashcards;
  if (!Array.isArray(cards) || cards.length < 1 || cards.length > 20) {
    throw new Error('invalid-flashcard-response');
  }
  return cards.map((card) => {
    if (
      !card ||
      typeof card !== 'object' ||
      typeof (card as { question?: unknown }).question !== 'string' ||
      typeof (card as { answer?: unknown }).answer !== 'string'
    ) {
      throw new Error('invalid-flashcard-response');
    }
    const question = (card as { question: string }).question.trim();
    const answer = (card as { answer: string }).answer.trim();
    if (!question || !answer || question.length > 500 || answer.length > 2000) {
      throw new Error('invalid-flashcard-response');
    }
    return { question, answer };
  });
}

export function parseQuizQuestions(text: string): Array<{
  question: string;
  options: string[];
  correctOptionIndex: number;
  explanation: string;
}> {
  const value = JSON.parse(text) as unknown;
  if (!value || typeof value !== 'object' || !('questions' in value)) {
    throw new Error('invalid-quiz-response');
  }
  const questions = (value as { questions: unknown }).questions;
  if (!Array.isArray(questions) || questions.length < 1 || questions.length > 20) {
    throw new Error('invalid-quiz-response');
  }
  return questions.map((item) => {
    if (!item || typeof item !== 'object') {
      throw new Error('invalid-quiz-response');
    }
    const question = (item as { question?: unknown }).question;
    const options = (item as { options?: unknown }).options;
    const correctIndex = (item as { correctOptionIndex?: unknown })
      .correctOptionIndex;
    const explanation = (item as { explanation?: unknown }).explanation;
    if (
      typeof question !== 'string' ||
      !question.trim() ||
      question.length > 500 ||
      !Array.isArray(options) ||
      options.length !== 4 ||
      !options.every(
        (option) => typeof option === 'string' && option.trim().length > 0,
      ) ||
      !Number.isInteger(correctIndex) ||
      (correctIndex as number) < 0 ||
      (correctIndex as number) > 3 ||
      typeof explanation !== 'string'
    ) {
      throw new Error('invalid-quiz-response');
    }
    return {
      question: question.trim(),
      options: options.map((option: string) => option.trim()),
      correctOptionIndex: correctIndex as number,
      explanation: explanation.slice(0, 1000),
    };
  });
}
