// Reference Example: Shared RFC 9457 Problem Details Contract (NestJS & Angular)

export interface ValidationFieldError {
  readonly field: string;
  readonly message: string;
}

export interface ProblemDetails {
  readonly type: string;
  readonly title: string;
  readonly status: number;
  readonly detail: string;
  readonly instance: string;
  readonly requestId?: string;
  readonly errors?: readonly ValidationFieldError[];
}
