import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "classSelect",
    "noClassMessage",
    "portraitOptions",
    "maleOption",
    "femaleOption",
    "maleRadio",
    "femaleRadio",
    "maleImage",
    "femaleImage",
    "maleName",
    "femaleName",
    "genderField",
    "submitButton",
    "portraitsData"
  ]

  connect() {
    this.portraits = JSON.parse(this.portraitsDataTarget.textContent)
    this.selectedPortrait = null
    
    // Set up click handlers for portrait options
    this.maleOptionTarget.addEventListener("click", () => this.selectPortrait("male"))
    this.femaleOptionTarget.addEventListener("click", () => this.selectPortrait("female"))
    
    // Check if class is already selected (e.g., after validation error)
    if (this.classSelectTarget.value) {
      this.classChanged()
    }
  }

  classChanged() {
    const selectedClass = this.classSelectTarget.value
    
    if (!selectedClass) {
      this.hidePortraitOptions()
      return
    }

    const classPortraits = this.portraits[selectedClass]
    
    if (!classPortraits) {
      this.hidePortraitOptions()
      return
    }

    this.showPortraitOptions(classPortraits)
    this.clearSelection()
  }

  hidePortraitOptions() {
    this.noClassMessageTarget.classList.remove("hidden")
    this.portraitOptionsTarget.classList.add("hidden")
    this.clearSelection()
  }

  showPortraitOptions(classPortraits) {
    this.noClassMessageTarget.classList.add("hidden")
    this.portraitOptionsTarget.classList.remove("hidden")

    // Update male portrait
    if (classPortraits.male) {
      this.maleOptionTarget.classList.remove("hidden")
      this.maleImageTarget.src = `/assets/portraits/${classPortraits.male.filename}.jpg`
      this.maleImageTarget.alt = classPortraits.male.display_name
      this.maleNameTarget.textContent = classPortraits.male.display_name
      this.maleRadioTarget.value = classPortraits.male.filename
    } else {
      this.maleOptionTarget.classList.add("hidden")
    }

    // Update female portrait
    if (classPortraits.female) {
      this.femaleOptionTarget.classList.remove("hidden")
      this.femaleImageTarget.src = `/assets/portraits/${classPortraits.female.filename}.jpg`
      this.femaleImageTarget.alt = classPortraits.female.display_name
      this.femaleNameTarget.textContent = classPortraits.female.display_name
      this.femaleRadioTarget.value = classPortraits.female.filename
    } else {
      this.femaleOptionTarget.classList.add("hidden")
    }
  }

  selectPortrait(gender) {
    // Clear previous selection
    this.maleOptionTarget.querySelector(".portrait-radio-card").classList.remove("selected")
    this.femaleOptionTarget.querySelector(".portrait-radio-card").classList.remove("selected")
    
    // Mark new selection
    if (gender === "male") {
      this.maleRadioTarget.checked = true
      this.maleOptionTarget.querySelector(".portrait-radio-card").classList.add("selected")
      this.genderFieldTarget.value = "male"
      this.selectedPortrait = this.maleRadioTarget.value
    } else {
      this.femaleRadioTarget.checked = true
      this.femaleOptionTarget.querySelector(".portrait-radio-card").classList.add("selected")
      this.genderFieldTarget.value = "female"
      this.selectedPortrait = this.femaleRadioTarget.value
    }
    
    this.updateSubmitButton()
  }

  clearSelection() {
    this.maleRadioTarget.checked = false
    this.femaleRadioTarget.checked = false
    this.maleOptionTarget.querySelector(".portrait-radio-card").classList.remove("selected")
    this.femaleOptionTarget.querySelector(".portrait-radio-card").classList.remove("selected")
    this.genderFieldTarget.value = ""
    this.selectedPortrait = null
    this.updateSubmitButton()
  }

  updateSubmitButton() {
    this.submitButtonTarget.disabled = !this.selectedPortrait
  }
}
