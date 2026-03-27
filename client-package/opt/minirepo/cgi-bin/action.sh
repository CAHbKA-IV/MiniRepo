#!/bin/bash
echo "Content-type: text/html"
echo ""

#QUERY_STRING=$*

action=${QUERY_STRING:0:3}
packet=asr-$(echo ${QUERY_STRING:8} | cut -d " " -f 1)

cat <<FEOF
<!DOCTYPE html>
<html lang="ru">
    <head>
FEOF
cat ../assets/head
if pgrep apt-get; then
  echo '        <meta http-equiv="refresh" content="5; URL=action.sh?wait" />'
else
  echo '        <meta http-equiv="refresh" content="0; URL=main.sh?warn" />'
fi
echo '    </head>'
cat ../assets/header
cat <<FEOF
        <!-- Section-->
        <section class="py-5">
           <div class="text-center">
           <br/><br/><br/><br/><br/><br/>
           <img src="../assets/loading.gif" style="width:120px" />
           <h5 class="fw-bolder">Подождите, пожалуйста...</h5>
           <br/><br/><br/><br/><br/><br/><br/><br/>
FEOF
cat <<FEOF
           <br/><br/><br/><br/><br/><br/><br/><br/>
           <br/><br/><br/><br/><br/><br/><br/><br/>
           </div>
        </section>
FEOF
cat ../assets/footer

case $action in
  rei)
    sudo /bin/apt-get -y -q reinstall $packet &>/dev/null &
    ;;
  add)
    sudo /bin/apt-get -y -q install $packet &>/dev/null &
    ;;
  del)
    (sudo /bin/apt-get -y -q remove $packet &>/dev/null && sudo /bin/apt-get -y -q autoremove &>/dev/null) &
    ;;
  rnw)
    sudo /bin/apt-get update &>/dev/null &
    ;;
  *)
    ;;
esac
