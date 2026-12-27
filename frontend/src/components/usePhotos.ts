import { useEffect, useRef, useState } from "react";

export const MAX_PHOTOS = 24; // per product, across all colors
export const MAX_PHOTO_BYTES = 5 * 1024 * 1024;
const TYPES = ["image/png", "image/jpeg", "image/webp"];

export interface Photo {
  id: number;
  file: File;
  url: string; // a temporary address for showing the file before it is uploaded
  color: string; // "" is a photo for any color
}

/** The photos picked for a new product. The first one is the main one. */
export function usePhotos() {
  const [photos, setPhotos] = useState<Photo[]>([]);
  const latest = useRef<Photo[]>([]);
  const nextId = useRef(0);
  latest.current = photos;

  const release = (photo: Photo) => photo.url && URL.revokeObjectURL?.(photo.url);
  useEffect(() => () => latest.current.forEach(release), []); // free memory on leaving

  /** Adds to what's there. Returns a message if some files couldn't be taken. */
  function add(files: File[], color = ""): string {
    const good = files.filter((f) => TYPES.includes(f.type) && f.size <= MAX_PHOTO_BYTES);
    const taken = good.slice(0, MAX_PHOTOS - photos.length);
    setPhotos([...photos, ...taken.map((file) => ({ id: nextId.current++, file, url: URL.createObjectURL?.(file) ?? "", color }))]);
    if (good.length < files.length) return "Photos must be PNG, JPEG or WebP, 5 MB or smaller.";
    if (taken.length < good.length) return `Up to ${MAX_PHOTOS} photos per product.`;
    return "";
  }

  function remove(id: number) {
    photos.filter((p) => p.id === id).forEach(release);
    setPhotos(photos.filter((p) => p.id !== id));
  }

  const makeMain = (id: number) =>
    setPhotos([...photos.filter((p) => p.id === id), ...photos.filter((p) => p.id !== id)]);

  function clear() {
    photos.forEach(release);
    setPhotos([]);
  }

  return { photos, add, remove, makeMain, clear };
}
