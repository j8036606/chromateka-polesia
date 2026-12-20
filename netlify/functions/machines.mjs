import handler from '../../api/machines.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/machines'};
export default adapt(handler);
