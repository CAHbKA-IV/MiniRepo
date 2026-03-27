#!/bin/bash
echo "Content-type: text/html"
echo ""

action=${QUERY_STRING:0:4}

cat <<FEOF
<!DOCTYPE html>
<html lang="ru">
    <head>
FEOF
cat ../assets/head
echo '    </head>'
cat ../assets/header
cat <<FEOF
        <!-- Section-->
        <section class="py-5">

FEOF

declare -A magic=()

filename=`ls /var/lib/apt/lists/*.mfnpnso.local_*asr-prod*amd64*_Packages 2>/dev/null`

if [[ "-$action" == "-warn" ]]; then
  echo '<div class="text-center"><b>После установки или удаления программ рекомендуется произвести перезагрузку компьютера!</b>'
  echo '</div>'
fi

if [[ ! -f "$filename" ]]; then
  echo '<div class="text-center">Список пакетов не получен, попробуйте позже... '
  echo '<a class="btn btn-outline-info mt-auto" href="action.sh?rnw=1">Получить список пакетов</a>'
  echo '</div>'
else

if [[ $(find "$filename" -mtime +7 -print) ]]; then
  echo '<div>Список пакетов старше 7 дней! Это может привести к ошибкам при установке программ. '
  echo '<a class="btn btn-outline-info mt-auto" href="action.sh?rnw=1">Обновить список пакетов</a>'
  echo '</div>'
fi

cat <<FEOF
            <div class="container px-4 px-lg-5 mt-5">
                <div class="row gx-4 gx-lg-5 row-cols-1 row-cols-md-2 row-cols-xl-3 justify-content-center">

FEOF

cat $filename | while read y
do
    if [ "$y" == "" ]; then
        if [ "${magic["Package"]:0:7}" == "asr-sw-" ]; then
            if dpkg -l ${magic["Package"]} &>/dev/null; then
                magic["Installed"]=1
            else
                magic["Installed"]=0
            fi

echo '                    <div class="col mb-5">'
echo '                        <div class="card h-100">'
	if [ ${magic["Installed"]} == 1 ]; then
echo '                            <!-- Sale badge-->'
echo '                            <div class="badge bg-dark text-white position-absolute" style="top: 0.5rem; right: 0.5rem">Установлен</div>'
        fi
echo '                            <!-- Product image-->'
echo '                            <img class="card-img-top" src="http://novrepprep.mfnpnso.local/lab/assets/450x300/'${magic["Package"]}'.jpg" alt="..." />'
echo '                            <!-- Product details-->'
echo '                            <div class="card-body p-4">'
echo '                                <div class="text-center">'
echo '                                    <!-- Product name-->'
echo '                                    <h5 class="fw-bolder">'
echo ${magic["Title"]}:
echo '</h5></div><div class "text-left">'
echo '                                    <!-- Product price-->'
echo ' '
echo ${magic["Description"]}
echo '                                </div>'
echo '                            </div>'
echo '                            <!-- Product actions-->'
echo '                            <div class="card-footer p-4 pt-0 border-top-0 bg-transparent">'
        if [ ${magic["Installed"]} = 1 ]; then
echo '                                <div class="text-center"><a class="btn btn-outline-info mt-auto" href="action.sh?rei='${magic["Package"]}'">Переустановить</a>'
echo '                                                         <a class="btn btn-outline-danger mt-auto" href="action.sh?del='${magic["Package"]}'">Удалить</a></div>'
        else
echo '                                <div class="text-center"><a class="btn btn-outline-success mt-auto"  href="action.sh?add='${magic["Package"]}'">Установить</a></div>'
        fi
echo '                            </div>'
echo '                        </div>'
echo '                    </div>'
        fi
    else
        if [[ $y =~ ^[A-Za-z0-9]+: ]]; then
            magic["$(echo $y | cut -d':' -f1)"]="$(echo $y | cut -d':' -f2 | xargs)"
            if [ "$(echo $y | cut -d':' -f1)" == "Description" ]; then
                magic["Title"]=${magic["Description"]}
                magic["Description"]=""
            fi
        else
            magic["Description"]="${magic["Description"]}<p>$y</p>"
        fi
    fi
done
fi
echo '</div></div>'
echo '</section>'
cat ../assets/footer