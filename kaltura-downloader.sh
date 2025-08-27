#/bin/bash

if [[ $# -ne 1 ]]; then
    echo 'Too many/few arguments, expecting one' >&2
    exit 1
fi

if ! [[ $1 =~ https:\/\/cfvod\.kaltura\.com\/hls\/.*\.ts$ ]]; then
	echo 'Expected a URL' >&2
	exit 1
fi

echo "Kaltura Video Downloader"
echo "------------------------"

url=$1
modified_url=$(echo "$url" | sed 's/hls/pd/' | sed -E 's|/[^/]+\.ts$||')
echo "Downloading modified url $modified_url"

curl -O "$modified_url"%
