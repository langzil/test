// app/javascript/controllers/stimulus-loading.js
export function definitionsFromContext(context) {
  return context.keys().map((key) => {
    return context(key).default
  })
}
