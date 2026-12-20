import handler from '../../api/logout.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/logout'};
export default adapt(handler);
