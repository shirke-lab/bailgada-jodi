package com.bailgada.bull;

import com.bailgada.common.ApiResponse;
import com.bailgada.common.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * बैल व्यवस्थापन API (फक्त मालकासाठी).
 */
@RestController
@RequestMapping("/api/bulls")
public class BullController {

    private final BullService bullService;

    public BullController(BullService bullService) {
        this.bullService = bullService;
    }

    @PostMapping
    public ApiResponse<BullDtos.BullResponse> create(@Valid @RequestBody BullDtos.BullUpsertRequest req) {
        return ApiResponse.ok("बैल जोडला", bullService.create(SecurityUtils.currentUserId(), req));
    }

    @PutMapping("/{id}")
    public ApiResponse<BullDtos.BullResponse> update(@PathVariable Long id,
                                                     @Valid @RequestBody BullDtos.BullUpsertRequest req) {
        return ApiResponse.ok(bullService.update(SecurityUtils.currentUserId(), id, req));
    }

    @GetMapping("/mine")
    public ApiResponse<List<BullDtos.BullResponse>> mine() {
        return ApiResponse.ok(bullService.listMine(SecurityUtils.currentUserId()));
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> deactivate(@PathVariable Long id) {
        bullService.deactivate(SecurityUtils.currentUserId(), id);
        return ApiResponse.ok("बैल काढला", null);
    }

    @PostMapping(value = "/{id}/photos", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<List<BullDtos.PhotoDto>> addPhotos(@PathVariable Long id,
                                                          @RequestPart("files") List<MultipartFile> files) {
        return ApiResponse.ok(bullService.addPhotos(SecurityUtils.currentUserId(), id, files));
    }

    @DeleteMapping("/{id}/photos/{photoId}")
    public ApiResponse<Void> deletePhoto(@PathVariable Long id, @PathVariable Long photoId) {
        bullService.deletePhoto(SecurityUtils.currentUserId(), id, photoId);
        return ApiResponse.ok("फोटो काढला", null);
    }
}
