import { Controller, Delete, Get, HttpCode, HttpStatus, Param, Query } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { Endpoint, HistoryBuilder } from 'src/decorators.js';
import { SharedLinkAdminQueryDto, SharedLinkAdminResponseDto } from 'src/dtos/shared-link.dto.js';
import { ApiTag, Permission } from 'src/enum.js';
import { Authenticated } from 'src/middleware/auth.guard.js';
import { SharedLinkService } from 'src/services/shared-link.service.js';
import { UUIDParamDto } from 'src/validation.js';

/** Administrative actions on shared links, for the content moderation of the Amarcord portal. */
@ApiTags(ApiTag.SharedLinks)
@Controller('admin/shared-links')
export class SharedLinkAdminController {
  constructor(private service: SharedLinkService) {}

  @Get(':id')
  @Authenticated({ permission: Permission.SharedLinkRead, admin: true })
  @Endpoint({
    summary: 'Retrieve any shared link',
    description: 'Retrieve a shared link whoever owns it: its owner, and whether an asset is reachable through it.',
    history: new HistoryBuilder().added('v3.5.0'),
  })
  getSharedLinkAdmin(
    @Param() { id }: UUIDParamDto,
    @Query() { assetId }: SharedLinkAdminQueryDto,
  ): Promise<SharedLinkAdminResponseDto> {
    return this.service.getAsAdmin(id, assetId);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @Authenticated({ permission: Permission.SharedLinkDelete, admin: true })
  @Endpoint({
    summary: 'Revoke any shared link',
    description: 'Delete a shared link whoever owns it.',
    history: new HistoryBuilder().added('v3.5.0'),
  })
  removeSharedLinkAdmin(@Param() { id }: UUIDParamDto): Promise<void> {
    return this.service.removeAsAdmin(id);
  }
}
