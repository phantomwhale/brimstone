import { Controller } from "@hotwired/stimulus"

// Picks a portrait from a gallery: stores its key in a hidden field and
// previews it in the frame.
export default class extends Controller {
  static targets = ["field", "preview"]

  select({ params: { portrait, url, name } }) {
    this.fieldTarget.value = portrait

    const image = document.createElement("img")
    image.src = url
    image.alt = name
    image.className = "portrait-image"
    this.previewTarget.replaceChildren(image)
  }
}
