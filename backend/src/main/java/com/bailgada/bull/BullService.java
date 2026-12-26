package com.bailgada.bull;

import com.bailgada.common.BusinessException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * बैल व फोटो यांचे व्यवसाय-तर्क. मालकी सर्व्हरवर तपासली जाते.
 */
@Service
public class BullService {

    private static final int MAX_PHOTOS = 3;

    private final BullRepository bullRepository;
    private final BullPhotoRepository photoRepository;
    private final StorageService storageService;
    private final BullMapper mapper;

    public BullService(BullRepository bullRepository,
                       BullPhotoRepository photoRepository,
                       StorageService storageService,
                       BullMapper mapper) {
        this.bullRepository = bullRepository;
        this.photoRepository = photoRepository;
        this.storageService = storageService;
        this.mapper = mapper;
    }

    @Transactional
    public BullDtos.BullResponse create(Long userId, BullDtos.BullUpsertRequest req) {
        Bull bull = new Bull();
        bull.setOwnerUserId(userId);
        apply(bull, req);
        bullRepository.save(bull);
        return mapper.toResponse(bull, List.of());
    }

    @Transactional
    public BullDtos.BullResponse update(Long userId, Long bullId, BullDtos.BullUpsertRequest req) {
        Bull bull = ownedBull(bullId, userId);
        apply(bull, req);
        bullRepository.save(bull);
        return mapper.toResponse(bull, photoRepository.findByBullIdOrderBySortOrderAsc(bullId));
    }

    @Transactional(readOnly = true)
    public List<BullDtos.BullResponse> listMine(Long userId) {
        return bullRepository.findByOwnerUserIdAndActiveTrueOrderByCreatedAtDesc(userId).stream()
                .map(b -> mapper.toResponse(b, photoRepository.findByBullIdOrderBySortOrderAsc(b.getId())))
                .toList();
    }

    @Transactional
    public void deactivate(Long userId, Long bullId) {
        Bull bull = ownedBull(bullId, userId);
        bull.setActive(false);
        bullRepository.save(bull);
    }

    @Transactional
    public List<BullDtos.PhotoDto> addPhotos(Long userId, Long bullId, List<MultipartFile> files) {
        ownedBull(bullId, userId);
        long existing = photoRepository.countByBullId(bullId);
        if (existing + files.size() > MAX_PHOTOS) {
            throw new BusinessException("जास्तीत जास्त " + MAX_PHOTOS + " फोटो देता येतात");
        }
        int order = (int) existing;
        for (MultipartFile f : files) {
            String rel = storageService.saveImage(f, "bulls");
            BullPhoto photo = new BullPhoto();
            photo.setBullId(bullId);
            photo.setFilePath(rel);
            photo.setSortOrder(order++);
            photoRepository.save(photo);
        }
        return photoRepository.findByBullIdOrderBySortOrderAsc(bullId).stream()
                .map(p -> new BullDtos.PhotoDto(p.getId(), storageService.publicUrl(p.getFilePath()), p.getSortOrder()))
                .toList();
    }

    @Transactional
    public void deletePhoto(Long userId, Long bullId, Long photoId) {
        ownedBull(bullId, userId);
        BullPhoto photo = photoRepository.findById(photoId)
                .filter(p -> p.getBullId().equals(bullId))
                .orElseThrow(() -> new BusinessException("फोटो सापडला नाही"));
        storageService.delete(photo.getFilePath());
        photoRepository.delete(photo);
    }

    /** मालकी तपासणी — इतरांचा बैल बदलता येऊ नये. */
    public Bull ownedBull(Long bullId, Long userId) {
        Bull bull = bullRepository.findById(bullId)
                .orElseThrow(() -> new BusinessException(HttpStatus.NOT_FOUND, "बैल सापडला नाही"));
        if (!bull.getOwnerUserId().equals(userId)) {
            throw new BusinessException(HttpStatus.FORBIDDEN, "हा बैल तुमचा नाही");
        }
        return bull;
    }

    private void apply(Bull bull, BullDtos.BullUpsertRequest req) {
        bull.setName(req.name());
        bull.setAge(req.age());
        bull.setColor(req.color());
        bull.setSide(req.side());
        bull.setType(req.type());
        bull.setDistrict(req.district());
        bull.setTaluka(req.taluka());
        bull.setVillage(req.village());
        bull.setApproxLat(req.approxLat());
        bull.setApproxLng(req.approxLng());
        bull.setShowNumber(req.showNumber());
    }
}
