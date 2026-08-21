#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

NUMBER=$(( RANDOM % 1000 + 1 ))

COUNTER=1

echo "Enter your username:"
read USERNAME

CHECK=$($PSQL "SELECT player FROM players WHERE player='$USERNAME'")

if ! [[ $USERNAME == $CHECK ]]; then
  NEW_PLAYER=$($PSQL "INSERT INTO players(player, games) VALUES('$USERNAME', 0)")
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  GAMES=$($PSQL "SELECT games FROM players WHERE player='$USERNAME'")
  BEST=$($PSQL "SELECT best FROM players WHERE player='$USERNAME'")
  echo "Welcome back, $USERNAME! You have played $GAMES games, and your best game took $BEST guesses."
fi

echo "Guess the secret number between 1 and 1000:"
read GUESS

while ! [[ $GUESS == $NUMBER ]]; do

  while ! [[ $GUESS =~ ^[0-9]+$ ]]; do
    echo "That is not an integer, guess again:"
    read GUESS
  done

  if [[ $GUESS -gt $NUMBER ]]; then
    echo "It's lower than that, guess again:"
    read GUESS
  elif [[ $GUESS -lt $NUMBER ]]; then
    echo "It's higher than that, guess again:"
    read GUESS
  fi

  ((COUNTER++))

done

if [[ $COUNTER -lt $BEST || -z $BEST ]]; then
  NEW_BEST=$($PSQL "UPDATE players SET best=$COUNTER WHERE player='$USERNAME'")
fi

TOTAL=$($PSQL "UPDATE players SET games=games+1 WHERE player='$USERNAME'")

echo "You guessed it in $COUNTER tries. The secret number was $NUMBER. Nice job!"
