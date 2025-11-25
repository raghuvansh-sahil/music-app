import cloudinary
import cloudinary.uploader
import uuid
from fastapi import Depends, File, Form, APIRouter, UploadFile
from database import get_database
from middleware.auth_middleware import auth_middleware
from models.favourite import Favourite
from models.song import Song
from pydantic_schemas.favourite_song import FavouriteSong
from sqlalchemy.orm import Session, joinedload

router = APIRouter()

cloudinary.config(  
    cloud_name = 'dnmod0fuz', 
    api_key = '155883836163131', 
    api_secret = 'qjHzNFN8u_n7c_O9zHrt-2nTzjU', 
    secure = True
)

@router.post('/upload', status_code = 201)
def upload_song(thumbnail: UploadFile = File(...), song: UploadFile = File(...), artist: str = Form(...), song_name: str = Form(...), hex_code: str = Form(...), 
                database: Session = Depends(get_database), user = Depends(auth_middleware)):
    id = str(uuid.uuid4())
    thumbnail_result = cloudinary.uploader.upload(thumbnail.file, resource_type = 'image', folder = f'songs/{id}')
    song_result = cloudinary.uploader.upload(song.file, resource_type = 'auto', folder = f'songs/{id}')

    song_tobeuploaded = Song(id = id, thumbnail_url = thumbnail_result['url'], song_url = song_result['url'], artist = artist, song_name = song_name, hex_code = hex_code)
    database.add(song_tobeuploaded)
    database.commit()

    database.refresh(song_tobeuploaded)
    return song_tobeuploaded

@router.get('/list')
def list_songs(database: Session = Depends(get_database),  user = Depends(auth_middleware)):
    songs = database.query(Song).all()
    return songs

@router.post('/favourite')
def favourite_song(song: FavouriteSong, database: Session = Depends(get_database), user = Depends(auth_middleware)):
    user_id = user['id']
    song_present = database.query(Favourite).filter(Favourite.song_id == song.id, Favourite.user_id == user_id).first()
    if song_present:
        database.delete(song_present)
        database.commit()
        return {"message": False}
    else:
        song_tobeadded = Favourite(id = str(uuid.uuid4()), song_id = song.id, user_id = user_id)
        database.add(song_tobeadded)
        database.commit()
        return {"message": True}
    
@router.get('/list/favourites')
def list_favourite_songs(database: Session = Depends(get_database),  user = Depends(auth_middleware)):
    user_id = user['id']
    favourite_songs = database.query(Favourite).filter(Favourite.user_id == user_id).options(joinedload(Favourite.song)).all()
    return favourite_songs