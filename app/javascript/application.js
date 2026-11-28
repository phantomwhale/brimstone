// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Hero updates morph the whole sheet. Server-rendered dialogs and disclosures
// never carry the `open` attribute, so stop morphing from closing them under
// the user; the dialog controller closes a modal once its form succeeds.
addEventListener("turbo:before-morph-attribute", (event) => {
  const toggles = event.target instanceof HTMLDialogElement || event.target instanceof HTMLDetailsElement
  if (toggles && event.detail.attributeName === "open") {
    event.preventDefault()
  }
})
