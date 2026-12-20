import '@testing-library/jest-dom/vitest';

beforeEach(() => void vi.spyOn(window, 'scrollTo').mockImplementation(() => {}));
