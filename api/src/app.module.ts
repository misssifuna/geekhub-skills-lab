
import { Module } from '@nestjs/common';
import { createObserveModule } from '@nestjs/observe';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { HealthController } from './health.controller';
import { AuthModule } from './auth/auth.module';
import { HuggingFaceMarkingService } from './ai-marking/huggingface-marking.service';
import { AiMarkingWorkflowService } from './ai-marking/ai-marking-workflow.service';
import { AiMarkingController } from './ai-marking/ai-marking.controller';

export const { ObserveModule, ObserveInstrument } = createObserveModule();

@Module({
  imports: [
    AuthModule,
    ObserveModule.forRoot({
      appKey: process.env.OBSERVE_APP_KEY ?? 'YOUR_APP_KEY',
      appSecret: process.env.OBSERVE_APP_SECRET ?? 'YOUR_APP_SECRET',
      serviceId: 'api',
    }),
  ],
  controllers: [AppController, HealthController, AiMarkingController],
  providers: [AppService, HuggingFaceMarkingService, AiMarkingWorkflowService],
  exports: [HuggingFaceMarkingService, AiMarkingWorkflowService],
})
export class AppModule {}
