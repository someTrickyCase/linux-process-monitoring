#!/bin/bash

#Load configuration
CONFIG_FILE="${CONFIG_FILE:-/etc/monitoring/monitoring.conf}"

if [[ -f "$CONFIG_FILE" ]]; 
  then source "$CONFIG_FILE"
  else
    echo "ERROR: Configuration file $CONFIG_FILE not found" >&2
    exit 1
fi

#Main logic
log_message() {
  echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" >> "$LOG_FILE"
}

get_process_info(){
  local pid=$(pgrep -x "$PROCESS_NAME")

  if [[ -n "$pid" ]];
    then ps -h -o pid,start_time,etimes -p "$pid" | awk '{print $1, $2, $3}'
    else return
  fi
}

CURRENT_INFO=$(get_process_info)
PREV_INFO=''  

if [[ -f "$STATE_FILE" ]]; 
  then PREV_INFO=$(cat "$STATE_FILE")
fi

if [[ -n  "$PREV_INFO" && -n "$CURRENT_INFO" ]]; 
  then
    PREV_PID=$(echo "$PREV_INFO" | awk '{print $1}')
    PREV_START=$(echo "$PREV_INFO" | awk '{print $2}')
    PREV_UPTIME=$(echo "$PREV_INFO" | awk '{print $3}')

    CURRENT_PID=$(echo "$CURRENT_INFO" | awk '{print $1}')
    CURRENT_START=$(echo "$CURRENT_INFO" | awk '{print $2}')
    CURRENT_UPTIME=$(echo "$CURRENT_INFO" | awk '{print $3}')

    if [[ 
        "$PREV_PID" != "$CURRENT_PID" || 
        "$PREV_START" != "$CURRENT_START" || 
        "$PREV_UPTIME" -gt "$CURRENT_UPTIME" 
      ]];
      then log_message "$LOG_MESSAGE"
    fi
fi

if [[ -n "$CURRENT_INFO" ]]; 
  then echo "$CURRENT_INFO" > "$STATE_FILE"
fi

if [[ -n "$CURRENT_INFO" ]]; then
  if curl -s -f --max-time "$CURL_TIMEOUT" "$MONITORING_URL" &>/dev/null; 
    then :
    else log_message "$ERROR_MESSAGE"
  fi
fi