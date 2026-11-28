// Good fixture: avoid console.log('debug') in production code
export function greet(name: string): string {
  return `Hello, ${name}`;
}
