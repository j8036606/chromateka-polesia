import handler from '../../api/login.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/login'};
export default adapt(handler);
