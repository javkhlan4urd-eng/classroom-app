"use client";

import { useRef, useState } from "react";
import { Camera, ImagePlus, X } from "lucide-react";

type Props = {
  onFileSelected: (file: File | null) => void;
  initialPreviewUrl?: string | null;
};

export default function PhotoCaptureInput({ onFileSelected, initialPreviewUrl }: Props) {
  const cameraInputRef = useRef<HTMLInputElement>(null);
  const galleryInputRef = useRef<HTMLInputElement>(null);
  const [preview, setPreview] = useState<string | null>(initialPreviewUrl || null);

  function handleFile(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    if (!file) return;
    setPreview(URL.createObjectURL(file));
    onFileSelected(file);
  }

  function clear() {
    setPreview(null);
    onFileSelected(null);
    if (cameraInputRef.current) cameraInputRef.current.value = "";
    if (galleryInputRef.current) galleryInputRef.current.value = "";
  }

  return (
    <div>
      {preview ? (
        <div className="relative w-40 h-40">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={preview} alt="Зураг" className="w-full h-full object-cover rounded-xl border border-gray-200" />
          <button
            type="button"
            onClick={clear}
            className="absolute -top-2 -right-2 w-7 h-7 rounded-full bg-white border border-gray-300 flex items-center justify-center text-gray-500 hover:text-red-500"
          >
            <X size={14} />
          </button>
        </div>
      ) : (
        <div className="flex gap-3">
          {/* Camera capture - opens device camera directly on mobile */}
          <button
            type="button"
            onClick={() => cameraInputRef.current?.click()}
            className="btn-secondary flex items-center gap-2"
          >
            <Camera size={16} /> Камераар авах
          </button>
          {/* Gallery / file picker - works on desktop and mobile */}
          <button
            type="button"
            onClick={() => galleryInputRef.current?.click()}
            className="btn-secondary flex items-center gap-2"
          >
            <ImagePlus size={16} /> Зураг сонгох
          </button>
        </div>
      )}

      <input
        ref={cameraInputRef}
        type="file"
        accept="image/*"
        capture="environment"
        className="hidden"
        onChange={handleFile}
      />
      <input
        ref={galleryInputRef}
        type="file"
        accept="image/*"
        className="hidden"
        onChange={handleFile}
      />
    </div>
  );
}
