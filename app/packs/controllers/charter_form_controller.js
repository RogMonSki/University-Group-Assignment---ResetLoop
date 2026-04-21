import { Controller } from "@hotwired/stimulus"

export default class CharterFormController extends Controller {
  static targets = [
    "form",
    "groupNameField",
    "goalsContainer",
    "goalField",
    "goalTemplate",
    "goalCount",
    "addButton",
    "destroyField"
  ]

  static values = {
    maxGoals: { type: Number, default: 20 }
  }

  connect() {
    this.goalIndex = this.goalFieldTargets.length
    this.updateGoalCount()
    this.updateAddButtonState()
  }

  toggleCharterType(event) {
    const isGroup = event.target.value === 'group'
    this.groupNameFieldTarget.style.display = isGroup ? '' : 'none'

    // Clear group name if switching to solo
    if (!isGroup) {
      const nameInput = this.groupNameFieldTarget.querySelector('input')
      if (nameInput) nameInput.value = ''
    }
  }

  addGoal(event) {
    event.preventDefault()

    if (this.visibleGoalsCount() >= this.maxGoalsValue) {
      alert(`Maximum of ${this.maxGoalsValue} goals allowed per charter.`)
      return
    }

    const template = this.goalTemplateTarget.innerHTML
    const newGoal = template.replace(/NEW_INDEX/g, this.goalIndex)

    this.goalsContainerTarget.insertAdjacentHTML('beforeend', newGoal)
    this.goalIndex++

    this.updateGoalCount()
    this.updateAddButtonState()
  }

  removeGoal(event) {
    event.preventDefault()

    const goalField = event.target.closest('.goal-fields')
    if (!goalField) return

    // If it's a persisted record (has destroy field), mark for destruction
    const destroyField = goalField.querySelector('[data-charter-form-target="destroyField"]')
    if (destroyField) {
      destroyField.value = '1'
      goalField.style.display = 'none'
    } else {
      // Otherwise just remove from DOM
      goalField.remove()
    }

    this.updateGoalCount()
    this.updateAddButtonState()
  }

  visibleGoalsCount() {
    return this.goalFieldTargets.filter(field => {
      return field.style.display !== 'none'
    }).length
  }

  updateGoalCount() {
    if (this.hasGoalCountTarget) {
      this.goalCountTarget.textContent = this.visibleGoalsCount()
    }
  }

  updateAddButtonState() {
    if (this.hasAddButtonTarget) {
      const atLimit = this.visibleGoalsCount() >= this.maxGoalsValue
      this.addButtonTarget.disabled = atLimit
      if (atLimit) {
        this.addButtonTarget.classList.add('disabled')
      } else {
        this.addButtonTarget.classList.remove('disabled')
      }
    }
  }
}
