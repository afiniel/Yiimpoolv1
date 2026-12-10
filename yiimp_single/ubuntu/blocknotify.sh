#!/usr/bin/env bash
##########################################
# Updated by Afiniel for Yiimpool use... #
##########################################
blocknotify stratum_one:$1 $2 $3
blocknotify stratum_two:$1 $2 $3
blocknotify stratum_three:$1 $2 $3
