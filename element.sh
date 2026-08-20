#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]; then
  echo 'Please provide an element as an argument.'
else
  if [[ $1 =~ ^[0-9]+$ ]]; then
    NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE atomic_number=$1")
    SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE atomic_number=$1")
    NAME=$($PSQL "SELECT name FROM elements WHERE atomic_number=$1")
  else
    NUMBER=$($PSQL "SELECT atomic_number FROM elements WHERE symbol='$1' OR name='$1'")
    SYMBOL=$($PSQL "SELECT symbol FROM elements WHERE symbol='$1' OR name='$1'")
    NAME=$($PSQL "SELECT name FROM elements WHERE symbol='$1' OR name='$1'")
  fi
  if ! [[ $NUMBER ]]; then
    echo "I could not find that element in the database."
  else
    TYPE=$($PSQL "SELECT type FROM properties INNER JOIN types ON properties.type_id = types.type_id WHERE atomic_number=$NUMBER;")
    MASS=$($PSQL "SELECT atomic_mass FROM properties WHERE atomic_number=$NUMBER")
    MELT=$($PSQL "SELECT melting_point_celsius FROM properties WHERE atomic_number=$NUMBER")
    BOIL=$($PSQL "SELECT boiling_point_celsius FROM properties WHERE atomic_number=$NUMBER")
    echo "The element with atomic number $NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
  fi
fi
