// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Hero updates morph the whole sheet. Server-rendered dialogs never carry the
// `open` attribute, so stop morphing from yanking an open modal out from under
// the user; the dialog controller closes it once its form succeeds.
addEventListener("turbo:before-morph-attribute", (event) => {
  if (event.target instanceof HTMLDialogElement && event.detail.attributeName === "open") {
    event.preventDefault()
  }
})
