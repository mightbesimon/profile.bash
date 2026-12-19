

# echo -n 123
# printf '\e[s'
# echo -n name: ${FAINT}placeholder
# printf '\e[u'
# read -p 'name: ' name
# echo $name



# # TODO turn csv into table
# # dequote


# a='1,2,3'
# IFS=',' for i in $a; do echo $i; done
a='11,222,3
"4444",5,6
'

# a='11	222	3
# "4444"	5	6
# '

# echo "$a" | column -c 80

echo $UNDERLINE$'\e[53m'
echo "$a" | column -t -s , | sed 's/ \([^ ]\)/▏\1/g; s/^/▏/; s/$/▕/'
echo $RESET
