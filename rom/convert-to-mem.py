#!/usr/bin/env python3

import argparse
from PIL import Image


def downsample(img, factor):
    if factor == 1:
        return img

    w, h = img.size
    new_w = w // factor
    new_h = h // factor

    return img.resize((new_w, new_h), Image.NEAREST)


def write_mi(img, filename):
    pixels = img.load()
    w, h = img.size

    total_pixels = w * h

    with open(filename, "w") as f:

        # Header
        f.write("#File_format=Bin\n")
        f.write(f"#Address_depth={total_pixels}\n")
        f.write("#Data_width=24\n")

        first_pixels = []

        for y in range(h):
            for x in range(w):
                r, g, b = pixels[x, y]

                if len(first_pixels) < 2:
                    first_pixels.append((r, g, b))

                value = (r << 16) | (g << 8) | b
                f.write(f"{value:024b}\n")

    return first_pixels


def main():

    parser = argparse.ArgumentParser(description="Convert PNG to FPGA .mi memory file")

    parser.add_argument("input", help="Input PNG file")
    parser.add_argument("-o", "--output", default="image.mi", help="Output .mi file")
    parser.add_argument("-d", "--downsample", type=int, default=1, help="Downsample factor")

    args = parser.parse_args()

    img = Image.open(args.input).convert("RGB")

    print(f"Original resolution: {img.width}x{img.height}")

    img = downsample(img, args.downsample)

    print(f"Output resolution: {img.width}x{img.height}")

    first_pixels = write_mi(img, args.output)

    print("First two pixels (Python format):")
    for i, p in enumerate(first_pixels):
        print(f"pixel{i}: {p}")

    print(f"MI file written to {args.output}")


if __name__ == "__main__":
    main()