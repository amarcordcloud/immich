import { Body, Controller, Delete, Param } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Endpoint, HistoryBuilder } from 'src/decorators.js';
import { AlbumOwnerUserParamDto, RemoveUserFromAlbumsResponseDto } from 'src/dtos/album.dto.js';
import { BulkIdResponseDto, BulkIdsDto } from 'src/dtos/asset-ids.response.dto.js';
import { ApiTag, Permission } from 'src/enum.js';
import { Authenticated } from 'src/middleware/auth.guard.js';
import { AlbumService } from 'src/services/album.service.js';
import { UUIDParamDto } from 'src/validation.js';

/** Administrative actions on albums, for the content moderation of the Amarcord portal. */
@ApiTags(ApiTag.Albums)
@Controller('admin')
export class AlbumAdminController {
  constructor(private service: AlbumService) {}

  @Delete('albums/:id/assets')
  @Authenticated({ permission: Permission.AlbumAssetDelete, admin: true })
  @Endpoint({
    summary: 'Remove assets from any album',
    description:
      "Remove assets from an album whoever owns it, without the access checks of a user. The assets stay in their owners' libraries and in other albums.",
    history: new HistoryBuilder().added('v3.5.0'),
  })
  removeAssetsFromAlbumAdmin(@Param() { id }: UUIDParamDto, @Body() dto: BulkIdsDto): Promise<BulkIdResponseDto[]> {
    return this.service.removeAssetsAsAdmin(id, dto);
  }

  @Delete('users/:id/album-users/:userId')
  @Authenticated({ permission: Permission.AlbumShare, admin: true })
  @Endpoint({
    summary: 'Remove a user from the albums of another user',
    description:
      'Remove a user from every album owned by another user (only direct sharing: albums owned by anyone else are not touched).',
    history: new HistoryBuilder().added('v3.5.0'),
  })
  removeUserFromOwnedAlbumsAdmin(
    @Param() { id, userId }: AlbumOwnerUserParamDto,
  ): Promise<RemoveUserFromAlbumsResponseDto> {
    return this.service.removeUserFromOwnedAlbums(id, userId);
  }
}
