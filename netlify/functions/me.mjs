import handler from '../../api/me.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/me'};
export default adapt(handler);
