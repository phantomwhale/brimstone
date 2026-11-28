import { Controller } from "@hotwired/stimulus"

// Wraps a native <dialog>: open/close actions, click-outside to dismiss,
// and auto-close once a form inside it submits successfully.
//
//   <div data-controller="dialog">
//     <button data-action="dialog#open">Add</button>
//     <dialog data-dialog-target="dialog" data-action="click->dialog#closeOnBackdrop turbo:submit-end->dialog#closeOnSuccess">
//       <button data-action="dialog#close">×</button>
//     </dialog>
//   </div>
export default class extends Controller {
  static targets = ["dialog"]
  static values = { open: Boolean }

  connect() {
    if (this.openValue) this.open()
  }

  open() {
    if (!this.dialogTarget.open) this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  closeOnSuccess(event) {
    if (event.detail.success) this.close()
  }
}
