import type { ChangeEvent } from "react";
import { MAX_PHOTOS, type Photo } from "./usePhotos";

interface Props {
  photos: Photo[];
  onAdd: (files: File[]) => void;
  onRemove: (id: number) => void;
  onMakeMain: (id: number) => void;
}

export default function PhotoPicker({ photos, onAdd, onRemove, onMakeMain }: Props) {
  function pick(event: ChangeEvent<HTMLInputElement>) {
    onAdd([...(event.target.files ?? [])]);
    event.target.value = ""; // so the same file can be picked again after removing it
  }

  return (
    <fieldset className="photos">
      <legend>Mockup photos ({photos.length} of {MAX_PHOTOS})</legend>
      <ul>
        {photos.map((photo, i) => (
          <li key={photo.id}>
            <img src={photo.url} alt={`Photo ${i + 1}: ${photo.file.name}`} />
            <button type="button" className="photos__remove" aria-label={`Remove photo ${i + 1}`} onClick={() => onRemove(photo.id)}>×</button>
            {i === 0 ? (
              <span className="photos__main">Main</span>
            ) : (
              <button type="button" className="photos__main" aria-label={`Make photo ${i + 1} the main one`} onClick={() => onMakeMain(photo.id)}>Set main</button>
            )}
          </li>
        ))}
        {photos.length < MAX_PHOTOS && (
          <li>
            <label className="photos__add">
              <span aria-hidden="true">+</span> Add photos
              <input type="file" aria-label="Add photos" accept="image/png,image/jpeg,image/webp" multiple onChange={pick} />
            </label>
          </li>
        )}
      </ul>
    </fieldset>
  );
}
