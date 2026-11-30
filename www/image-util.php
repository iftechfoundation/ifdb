<?php
include_once "dbconnect.php";

// --------------------------------------------------------------------------
// Fetch an image, given the ID.  Returns an array (image binary data,
// image format name).
//
function fetch_image($imageID, $getPic)
{
    if ($imageID === null || $imageID === '') {
        return [null, null];
    }

    // parse the image ID:  <dbnum>:<image key>
    $parts = explode(":", (string)$imageID, 2);
    if (count($parts) < 2) {
        return [null, null];
    }
    [$dbnum, $key] = $parts;

    // connect to the database encoded in the ID
    $db = imageDbConnect((int)$dbnum);
    if (!$db)
        return [null, null];

    // set up to get or skip the image data stream
    $imgcol = ($getPic ? "img" : "null");

    // fetch the image at the given key
    $key = mysql_real_escape_string($key, $db);
    $result = mysql_query(
        "select $imgcol, format, copystat, copyright, userid
         from images where id='$key'", $db);

    $row = $result ? mysql_fetch_row($result) : false;
    return $row ?: [null, null];
}

// Public local-dev has no production images dump. When an image is
// missing locally, send the browser to ifdb.org, which still has the
// original artwork. Newly uploaded local images are served from MySQL
// and never reach this fallback.
function redirectMissingImageToProductionIfLocal()
{
    if (localImageCredentials() !== null) {
        return false;
    }
    if (!isLocalImageFallbackHost()) {
        return false;
    }
    if (empty($_SERVER['REQUEST_URI'])) {
        return false;
    }

    $production = defined('PRODUCTION_SERVER_NAME') ? PRODUCTION_SERVER_NAME : 'ifdb.org';

    // Local pagevsn can run ahead of production after test edits.
    // Omit version so ifdb.org serves its current cover instead of 404ing.
    $parts = parse_url($_SERVER['REQUEST_URI']);
    $path = $parts['path'] ?? '/';
    $query = [];
    if (!empty($parts['query'])) {
        parse_str($parts['query'], $query);
    }
    unset($query['version']);
    $qs = http_build_query($query);
    $location = "https://" . $production . $path . ($qs !== "" ? "?$qs" : "");

    header("HTTP/1.1 302 Found");
    header("Location: $location");
    exit();
}

// ------------------------------------------------------------------------
//
// Create a transparent image resource of the given size
//
function newTransparentImage($x, $y)
{
    // create a true-color image of the given size
    $r = imagecreatetruecolor($x, $y);
    imagesavealpha($r, true);;

    // we want to set the transparency in the new image, not combine it
    imagealphablending($r, false);

    // allocate a transparent pixel color
    $transparent = imagecolorallocatealpha($r, 0, 0, 0, 127);

    // fill the whole image with the transparent color
    imagefilledrectangle($r, 0, 0, $x+1, $y+1, $transparent);

    // turn alpha blending back on
    imagealphablending($r, true);

    // return the new image
    return $r;
}

// --------------------------------------------------------------------------
// send an image, possibly with a thumbnail setting
//
define("SIF_RAW", 0x0001);
function sendImage($imgData, $imgFmt, $thumbnail, $flags = 0)
{
    // make sure there's an image
    if (is_null($imgData)) {
        redirectMissingImageToProductionIfLocal();
        exit("No image is available");
    }

    // Get the MIME type, assuming for now that it's an image.  For image
    // types, the MIME type is simply "image/X", where X is our format code
    $mimeType = "image/$imgFmt";

    // if it's a font, check for image renderings
    if ($imgFmt == "ttf") {
        // It's a font.  If they want a thumbnail, just send the TTF icon.
        // Otherwise, if they want it as an image (not as the raw file),
        // render a sample page for the font.  If they want it raw, just
        // send the raw data.

        if (!is_null($thumbnail)) {
            // they want a thumbanil - simply send the TTF icon
            $imgData = file_get_contents("img/ttf_icon.gif");
            $thumbnail = null;
            $imgFmt = "gif";
            $mimeType = "image/gif";
        } else if (($flags & SIF_RAW) != 0) {
            // they want the raw font data - simply send the data,
            // with the TTF MIME type
            $mimeType = "application/x-font-ttf";
        } else {
            // They want an image rendering of the data.  Prepare a
            // sample character set page based on the font.

            // create a temporary file from the font
            $tmpfile = tempnam("/tmp", "ttf");
            $fp = fopen($tmpfile, "wb");
            fwrite($fp, $imgData);
            fclose($fp);

            // set up an image for the sample
            $wid = 500;
            $ht = 200;
            $im = imagecreatetruecolor($wid, $ht);

            // set up some colors
            $white = imagecolorallocate($im, 255, 255, 255);
            $black = imagecolorallocate($im, 0, 0, 0, 0);

            // render the sample page
            imagefilledrectangle($im, 0, 0, $wid, $ht, $white);
            imagettftext($im, 12, 0, 0, 17, $black, $tmpfile,
                         ttf_family_name($imgData));
            imageline($im, 0, 25, $wid, 25, $black);
            imagettftext($im, 20, 0, 0, 50, $black, $tmpfile,
                         "abcdefghijklmnopqrstuvwxyz\n"
                         . "ABCDEFGHIJKLMNOPQRSTUVWXYZ\n"
                         . "1234567890.:,;(:*!?'\")\n");

            // send the constructed image as a jpeg, and we're done
            imagejpeg($im);
            return;
        }
    }

    // if they only want the thumbnail, resize it
    if (!is_null($thumbnail)) {
        // get the thumbnail sizes
        $parts = explode("x", (string)$thumbnail, 2);
        $sx = (int)($parts[0] ?? 0);
        $sy = (int)($parts[1] ?? 0);

        // get the image data
        $source = imagecreatefromstring($imgData);
        if ($source === false) {
            exit("No image is available");
        }
        $ix = imagesx($source);
        $iy = imagesy($source);

        // only generate a thumbnail if it's SMALLER than the actual size
        if ($sx < $ix || $sy < $iy) {
            // apply the default and maximum settings
            if ($sx <= 0 || $sy <= 0)
                [$sx, $sy] = [175, 175];
            else if ($sx > 250 || $sy > 250)
                [$sx, $sy] = [250, 250];

            // Figure the scaled size, maintaining the aspect ratio.
            // First try scaling so that the width just fits the bounding
            // width.  If that makes the height too tall, rescale so that
            // the height fits the bounding height.
            $cx = $cy = 0;
            if ($iy != 0) {
                $cx = $sx;
                $cy = $iy * $sx / $ix;
            }
            if ($cy > $sy && $ix != 0) {
                $cy = $sy;
                $cx = $ix * $sy / $iy;
            }

            // generate the thumbnail image
            $thumb = newTransparentImage($sx, $sy);
            imagecopyresampled(
                $thumb,
                $source,
                ($sx - $cx) / 2,
                ($sy - $cy) / 2,
                0,
                0,
                $cx,
                $cy,
                $ix,
                $iy
            );

            // send it in the original format, or jpeg if unrecognized
            if ($imgFmt == "gif") {
                header("Content-type: image/gif");
                imagegif($thumb);
            } else if ($imgFmt == "png") {
                header("Content-type: image/png");
                imagepng($thumb, null, 0);
            } else {
                header("Content-type: image/jpeg");
                imagejpeg($thumb);
            }

            // we've finished sending the image
            return;
        }
    }

    // send the image exactly as it's stored
    header("Content-length: " . strlen($imgData));
    header("Content-type: $mimeType");
    echo $imgData;
}
