import { Controller } from "@hotwired/stimulus"

// Discreet "‹ Back" link. Goes back through browser history when the previous
// page was inside ReelScore (keeps search results and scroll position), and
// follows its own href otherwise (opened from a shared link, a fresh tab, etc).
const KEY = "rs-entry-pages"
let firstLoad = true

const restorationId = () => window.history.state?.turbo?.restorationIdentifier

const entryPages = () => {
  try { return JSON.parse(sessionStorage.getItem(KEY)) || [] } catch (e) { return [] }
}

document.addEventListener("turbo:load", () => {
  if (!firstLoad) return
  firstLoad = false
  let external = true
  try { external = !document.referrer || new URL(document.referrer).origin !== window.location.origin } catch (e) {}
  if (!external && window.history.length > 1) return
  const id = restorationId()
  if (!id) return
  try { sessionStorage.setItem(KEY, JSON.stringify(entryPages().concat(id).slice(-20))) } catch (e) {}
})

export default class extends Controller {
  go(event) {
    const id = restorationId()
    if (window.history.length < 2 || !id || entryPages().includes(id)) return
    event.preventDefault()
    window.history.back()
  }
}
