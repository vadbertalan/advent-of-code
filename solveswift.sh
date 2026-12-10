#!/usr/bin/env bash
# This script sets up the environment for Advent of Code challenges.
# It accepts the following command-line arguments:
#   -y, --year <YEAR> : Specifies the year of the challenge.
#   -d, --day <DAY>   : Specifies the day of the challenge.
#   -h, --help        : Displays usage information.
#
# Example usage:
#   ./solveswift.sh -y 2023 -d 1
#
# The script processes the provided arguments and passes them to the Swift program `setup.swift`.
# If no arguments are provided, the script will end up calling `swift setup.swift` without any arguments,
# which will set up the environment for the current year and day.

usage() {
  echo "Usage: $0 [-y|--year <YEAR>] [-d|--day <DAY>]"
}

ARGS=()
while [[ $# -gt 0 ]]; do
  case $1 in
    -y|--year)
      ARGS+=(-y "${2:-}")
      shift # past argument
      shift # past value
      ;;
    -d|--day)
      ARGS+=(-d "${2:-}")
      shift # past argument
      shift # past value
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option $1"
      usage
      exit 1
      ;;
  esac
done

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

swift setup.swift ${ARGS[@]+"${ARGS[@]}"}
STATUS=$?

# Tell SwiftPM (and so the editor too) about the new day
utils-swift/gen/syncdays.sh

exit $STATUS
