import handler from '../../api/agent.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/agent'};
export default adapt(handler);
