import type { CapacitorConfig } from '@capacitor/cli';
const role = process.env.APP_ROLE || 'client';
const config: CapacitorConfig = {
  appId: role === 'admin' ? 'br.com.nortesolar.admin' : 'br.com.nortesolar.cliente',
  appName: role === 'admin' ? 'NORTE SOLAR ADM' : 'NORTE SOLAR',
  webDir: 'dist',
  bundledWebRuntime: false
};
export default config;
