import { HealthController } from './health.controller';

describe('HealthController', () => {
  let healthController: HealthController;

  beforeEach(() => {
    healthController = new HealthController();
  });

  it('returns the API health contract with an ISO timestamp', () => {
    const response = healthController.check();

    expect(response.status).toBe('ok');
    expect(response.service).toBe('geekhub-skills-lab-api');
    expect(Number.isNaN(Date.parse(response.timestamp))).toBe(false);
    expect(new Date(response.timestamp).toISOString()).toBe(response.timestamp);
  });
});
