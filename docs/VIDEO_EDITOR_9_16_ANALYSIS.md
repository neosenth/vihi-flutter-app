# Video editor: 9:16 lock and preview = export — analysis

## Goal
1. Export matches what is previewed in the edit screen.
2. Enforce 9:16 for both the canvas and the exported video.
3. Remove any option to change aspect ratio (canvas or export).

## Current setup
- **Editor**: `pro_image_editor` (`ProImageEditor.video`) with a crop/rotate sub-editor.
- **Crop config**: `CropRotateEditorConfigs()` with defaults — multiple aspect ratios and the aspect ratio tool visible.
- **Preview**: Video player uses native video aspect ratio; the editor draws the crop overlay on top. The exported frame is the content **inside** the crop rect.
- **Export**: Uses `CompleteParameters` from the editor (crop rect → cropX, cropY, cropWidth, cropHeight) and scales to fit 1080×1920.

## Can we do it with the current editor?

**Yes.** No separate editor or approach is required.

### 1. Lock aspect ratio and remove the control
`CropRotateEditorConfigs` supports:
- **`initAspectRatio`** (e.g. `9/16`) — initial crop is 9:16.
- **`aspectRatios`** — we can pass a **single** option, e.g. `[AspectRatioItem(text: '9:16', value: 9/16)]`, so the only “choice” is 9:16.
- **`tools`** — we can **omit** `CropRotateTool.aspectRatio` so the aspect ratio **button is not shown**. The user cannot change aspect ratio; with `initAspectRatio: 9/16` the crop stays 9:16.

So we can enforce 9:16 and remove the option to change aspect ratio entirely within the current editor.

### 2. Preview = export
The editor shows the video with the crop overlay. The exported frame is exactly the content inside that crop. So:
- If the crop is fixed to 9:16, the export is that 9:16 region.
- What you see inside the crop in the editor is what you get in the export. No separate “preview path” is needed.

### 3. Export dimensions
We already use the editor’s crop (cropWidth, cropHeight, cropX, cropY) and scale to fit 1080×1920. For a 9:16 crop, that scaling is uniform and the result is exactly **1080×1920**, 9:16.

## Conclusion
- Use the **current** editor; no separate implementation (e.g. custom crop-only screen) is required.
- Configure **CropRotateEditorConfigs**:  
  `initAspectRatio: 9/16`,  
  `aspectRatios: [AspectRatioItem(text: '9:16', value: 9/16)]`,  
  `tools: [CropRotateTool.rotate, CropRotateTool.flip, CropRotateTool.reset]` (no `CropRotateTool.aspectRatio`).
- Export pipeline already produces 9:16 when the crop is 9:16; no change needed there for aspect.

## Optional UX
- Optionally wrap the editor content in a 9:16 aspect ratio so the whole preview “frame” is 9:16 (letterboxing around the editor). Not required for correctness.
