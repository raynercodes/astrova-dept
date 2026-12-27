import type { ChangeEvent } from "react";
import { MAX_PHOTOS, type Photo } from "./usePhotos";

interface Props {
  color: string; // "" for the any color group
  colors: string[];
  photos: Photo[]; // every photo of the product; this box shows its own
  onAdd: (files: File[]) => void;
  onRemove: (id: number) => void;
  onMakeMain: (id: number) => void;
}

export default function PhotoPicker({ color, colors, photos, onAdd, onRemove, onMakeMain }: Props) {
  // A color that was deleted from the list leaves its photos in the any color group
  const groupOf = (p: Photo) => (colors.includes(p.color) ? p.color : "");
  const mine = photos.filter((p) => groupOf(p) === color);
  function pick(event: ChangeEvent<HTMLInputElement>) {
    onAdd([...(event.target.files ?? [])]);
    event.target.value = ""; // so the same file can be picked again after removing it
  }

  return (
    <fieldset className="photos">
      <legend>{color ? `Photos of ${color}` : colors.length ? "Photos for any color" : "Mockup photos"} ({mine.length})</legend>
      <ul>
        {mine.map((photo, i) => {
          const number = photos.indexOf(photo) + 1; // unique across all the boxes
          return (
            <li key={photo.id}>
              <img src={photo.url} alt={`Photo ${number}: ${photo.file.name}`} />
              <button type="button" className="photos__remove" aria-label={`Remove photo ${number}`} onClick={() => onRemove(photo.id)}>×</button>
              {i === 0 ? (
                <span className="photos__main">{color ? "Shown first" : "Main"}</span>
              ) : (
                <button type="button" className="photos__main" aria-label={`Make photo ${number} the main one`} onClick={() => onMakeMain(photo.id)}>Set first</button>
              )}
            </li>
          );
        })}
        {photos.length < MAX_PHOTOS && (
          <li>
            <label className="photos__add">
              <span aria-hidden="true">+</span> Add photos
              <input type="file" aria-label={color ? `Add photos for ${color}` : "Add photos"} accept="image/png,image/jpeg,image/webp" multiple onChange={pick} />
            </label>
          </li>
        )}
      </ul>
    </fieldset>
  );
}
