#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# display services function
DISPLAY_SERVICES() {
  echo "$($PSQL "SELECT service_id || ') ' || name FROM services ORDER BY service_id")"
}

# main program loop
while true
do
  DISPLAY_SERVICES

  read SERVICE_ID_SELECTED

  # check if valid service
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")

  if [[ -z $SERVICE_NAME ]]
  then
    continue
  fi

  # get phone
  echo "Enter your phone number:"
  read CUSTOMER_PHONE

  # check customer
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")

  if [[ -z $CUSTOMER_NAME ]]
  then
    echo "I don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME

    INSERT_CUSTOMER_RESULT=$($PSQL \
    "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
  fi

  # get time
  echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
  read SERVICE_TIME

  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")

  # insert appointment
  INSERT_APPOINTMENT_RESULT=$($PSQL \
  "INSERT INTO appointments(customer_id, service_id, time)
   VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

  break
done