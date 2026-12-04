#!/bin/sh
#
# build-vols.sh - build the custom(ADM)-installable VOLs distribution from the
#                 prebuilt binary and CA bundle in this repository.
#
# Runs ON a SCO OpenServer box, because it needs SCO's Custom Distribution
# Mastering Toolkit (component SCO:cdmt, shipped on the OpenServer media).
# Check with: type cdmtParse
#
# It also needs mkvol.sh, the wrapper that drives CDMT. Point $MKVOL at it, or
# leave it on the default path below.
#
#   MKVOL=/u1/mkvol.sh sh vols/build-vols.sh
#
# Output: $OUT/archives/TAPE/VOL.000.00{0,1,2}, which are the three files
# committed under vols/ in this repository.
#
# Written for the original Bourne shell: backticks, no $(...).

VERSION=7.88.1
CODE=CURL
VENDOR=Tachytelic

MKVOL=${MKVOL:-/u1/mkvol.sh}
OUT=${OUT:-/u1/vols/$CODE}
STAGE=${STAGE:-/u1/stage/curl}

# repo root, from this script's location
here=`dirname $0`
REPO=`cd $here/.. && pwd`

[ -f "$MKVOL" ] || { echo "build-vols.sh: no mkvol.sh at $MKVOL (set \$MKVOL)" >&2; exit 1; }
[ -f "$REPO/prebuilt/curl" ] || { echo "build-vols.sh: $REPO/prebuilt/curl missing" >&2; exit 1; }
[ -f "$REPO/extras/cacert.pem" ] || { echo "build-vols.sh: $REPO/extras/cacert.pem missing" >&2; exit 1; }

# Stage the component root. The layout here is what ends up under
# /opt/K/$VENDOR/$CODE/$VERSION/ on the installed system.
#
# cert.pem must be at ./etc/ssl/cert.pem: with the default export prefix of
# /usr/local that exports to /usr/local/etc/ssl/cert.pem, which is the CA
# bundle path compiled into the binary.
rm -rf $STAGE
mkdir -p $STAGE/bin $STAGE/etc/ssl
cp $REPO/prebuilt/curl      $STAGE/bin/curl
cp $REPO/extras/cacert.pem  $STAGE/etc/ssl/cert.pem

# Both files are public. mkvol.sh's default only exports ./bin and
# ./share/man, so name them explicitly.
cat > $STAGE.export <<EOF
./bin/curl
./etc/ssl/cert.pem
EOF

/bin/sh $MKVOL \
	-c $CODE \
	-V $VERSION \
	-v $VENDOR \
	-t $STAGE \
	-e $STAGE.export \
	-o $OUT \
	-D curl \
	-d "curl $VERSION with TLS for SCO OpenServer 5"
