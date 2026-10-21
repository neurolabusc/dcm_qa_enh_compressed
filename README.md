## About

`dcm_qa_enh_compressed` is a DICOM to NIfTI validator script and dataset. It is similar to [dcm_qa](https://github.com/neurolabusc/dcm_qa), but tests enhanced (multi-frame) DICOM stored with compressed transfer syntaxes.

Enhanced DICOM stores a whole series in one file, and the frame order in the file does not have to match the NIfTI order. dcm2niix sorts frames using Dimension Index Values (0020,9157). Archives (PACS) often store enhanced DICOM with lossless compression, where each frame is a separate encapsulated fragment, so the frames are decoded one at a time. This dataset checks that compressed files convert exactly like their uncompressed originals.

## Data

The same three enhanced DICOMs are provided under five transfer syntaxes:

| Folder | Transfer Syntax | UID |
|---|---|---|
| `In/raw` | Explicit VR Little Endian (uncompressed original) | 1.2.840.10008.1.2.1 |
| `In/jpegls` | JPEG-LS Lossless | 1.2.840.10008.1.2.4.80 |
| `In/j2k` | JPEG 2000 Lossless | 1.2.840.10008.1.2.4.90 |
| `In/rle` | RLE Lossless | 1.2.840.10008.1.2.5 |
| `In/jpeg` | JPEG Lossless, Non-Hierarchical, First-Order Prediction (Process 14 SV1) | 1.2.840.10008.1.2.4.70 |

| File | Source | Why it is here |
|---|---|---|
| `canon_dti.dcm` | [dcm_qa_canon_enh](https://github.com/neurolabusc/dcm_qa_canon_enh) series 12000 | 4D DTI (80×80×40×13, signed 16-bit) stored slice-major: frames must be regrouped into volumes; carries bval/bvec |
| `philips_asl.dcm` | [dcm_qa_philips_asl_enh](https://github.com/neurolabusc/dcm_qa_philips_asl_enh) series 301 | one file split into eight inversion-time outputs |
| `philips_fmap.dcm` | [dcm_qa_philips_enh](https://github.com/neurolabusc/dcm_qa_philips_enh) series 2001 | one file split into two echoes × magnitude/phase |

The compressed copies were made with GDCM 3 `gdcmconv`, and each was confirmed to decode back to the original pixel data bit-for-bit (`gdcmconv --raw`):

```
gdcmconv --jpegls In/raw/X.dcm In/jpegls/X.dcm
gdcmconv --j2k    In/raw/X.dcm In/j2k/X.dcm
gdcmconv --rle    In/raw/X.dcm In/rle/X.dcm
gdcmconv --jpeg   In/raw/X.dcm In/jpeg/X.dcm
```

## Running

`batch.sh` converts each folder into `Out/<syntax>` and compares it with the single `Ref` folder, which was created from `In/raw`. Every syntax must match exactly. Requires a dcm2niix built with JPEG-LS and JPEG 2000 support.

## History

dcm2niix v1.0.20261011 and earlier fail this test (fixed in v1.0.20261021):

- JPEG-LS, JPEG 2000 and RLE: the Dimension Index frame order was not applied when frames were decoded one at a time, so 4D volumes were transposed and split series mixed frames from different outputs.
- JPEG Lossless (.70): wrong pixel data for the multi-frame file, lost bval/bvec, and a crash.

## License

The source DICOMs keep the licenses of their original repositories (BSD 2-Clause).
