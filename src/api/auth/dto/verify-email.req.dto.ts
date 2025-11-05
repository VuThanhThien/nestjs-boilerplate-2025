import { StringField } from '@/decorators/field.decorators';
import { IsNotEmpty } from 'class-validator';

export class VerifyEmailReqDto {
  @StringField()
  @IsNotEmpty()
  token: string;
}
