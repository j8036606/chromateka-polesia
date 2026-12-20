import handler from '../../api/recipes.js';
import {adapt} from './_adapter.mjs';
export const config={path:'/api/recipes'};
export default adapt(handler);
