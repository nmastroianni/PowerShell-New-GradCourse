#!/usr/bin/env zsh

new_course_structure() {
  # --- Colors ---
  local RED='\033[0;31m'
  local GREEN='\033[0;32m'
  local YELLOW='\033[0;33m'
  local CYAN='\033[0;36m'
  local BOLD='\033[1m'
  local DIM='\033[2m'
  local RESET='\033[0m'

  # --- Defaults ---
  local course_name=""
  local target_path="${PWD}"
  local module_count=10
  local module_path=""
  local module_name=""
  local subfolders=("Readings" "Assignments")

  # --- Parse arguments ---
  while getopts ":c:p:m:" opt; do
    case $opt in
      c) course_name="$OPTARG" ;;
      p) target_path="$OPTARG" ;;
      m) module_count="$OPTARG" ;;
      \?) echo -e "${RED}✗ Unknown option: -$OPTARG${RESET}" >&2; return 1 ;;
      :) echo -e "${RED}✗ Option -$OPTARG requires an argument.${RESET}" >&2; return 1 ;;
    esac
  done

  # --- Prompt for course name if not provided ---
  if [[ -z "$course_name" ]]; then
    echo -e "${YELLOW}Enter course name (e.g. HE6123): ${RESET}"
    read course_name
  fi

  if [[ -z "$course_name" ]]; then
    echo -e "${RED}✗ Error: Course name cannot be empty.${RESET}" >&2
    return 1
  fi

  # --- Banner ---
  echo ""
  echo -e "${BOLD}${CYAN}╔══════════════════════════════════════╗${RESET}"
  echo -e "${BOLD}${CYAN}║     Course Structure Generator       ║${RESET}"
  echo -e "${BOLD}${CYAN}╚══════════════════════════════════════╝${RESET}"
  echo ""
  echo -e "${YELLOW}  Course Name:  ${BOLD}$course_name${RESET}"
  echo -e "${YELLOW}  Target Path:  ${BOLD}$target_path${RESET}"
  echo -e "${YELLOW}  Module Count: ${BOLD}$module_count${RESET}"
  echo ""

  # --- Create base path if needed ---
  if [[ ! -d "$target_path" ]]; then
    echo -e "${YELLOW}  → Creating base directory...${RESET}"
    /usr/bin/mkdir -p "$target_path" || {
      echo -e "${RED}  ✗ Error: Could not create base path '$target_path'.${RESET}" >&2
      return 1
    }
    echo -e "${GREEN}  ✓ Base directory ready${RESET}"
  fi

  # --- Build course path ---
  local course_path="${target_path}/${course_name}"

  if [[ -d "$course_path" ]]; then
    echo -e "${RED}  ✗ Error: Course folder '$course_path' already exists.${RESET}" >&2
    return 1
  fi

  echo -e "${CYAN}  → Creating course folder...${RESET}"
  /usr/bin/mkdir -p "$course_path" || {
    echo -e "${RED}  ✗ Error: Could not create course folder.${RESET}" >&2
    return 1
  }
  echo -e "${GREEN}  ✓ $course_path${RESET}"
  echo ""

  # --- Create module structure ---
  for (( i = 1; i <= module_count; i++ )); do
    module_path="${course_path}/Module ${i}"

    echo -e "${CYAN}  [${i}/${module_count}] Module ${i}${RESET}"

    /usr/bin/mkdir -p "$module_path"

    for subfolder in "${subfolders[@]}"; do
      /usr/bin/mkdir -p "${module_path}/${subfolder}"
      echo -e "${DIM}        → $subfolder${RESET}"
    done

    echo -e "${GREEN}        ✓ Done${RESET}"
  done

  # --- Summary ---
  echo ""
  echo -e "${BOLD}${GREEN}╔══════════════════════════════════════╗${RESET}"
  echo -e "${BOLD}${GREEN}║           ✓ Setup Complete!          ║${RESET}"
  echo -e "${BOLD}${GREEN}╚══════════════════════════════════════╝${RESET}"
  echo ""
  echo -e "${GREEN}  ${BOLD}$module_count modules${RESET}${GREEN} created for ${BOLD}$course_name${RESET}"
  echo -e "${GREEN}  📁 $course_path${RESET}"
  echo ""
}