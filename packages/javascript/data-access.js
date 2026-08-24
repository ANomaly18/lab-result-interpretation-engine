import { ENGINE_DATA } from './data.js';

function deepFreeze(value) {
  if (value && typeof value === 'object' && !Object.isFrozen(value)) {
    Object.freeze(value);
    for (const child of Object.values(value)) deepFreeze(child);
  }
  return value;
}

deepFreeze(ENGINE_DATA);

export const AppVersions = ENGINE_DATA.appVersions;
export const clinicalRuleSet = ENGINE_DATA.ruleSet;
export const recommendationData = ENGINE_DATA.recommendation;
export const recommendationItems = recommendationData.items;
export const recommendationPackages = Object.freeze(Object.fromEntries(
  Object.entries(recommendationData.packages).map(([id, value]) => [
    id,
    Object.freeze({
      id: value.id,
      items: Object.freeze(value.itemKeys.map((key) => recommendationItems[key])),
      disclaimers: value.disclaimers,
    }),
  ]),
));
export const nutritionObjects = recommendationData.objects;
export const recommendationObjectAdvices = recommendationData.objectAdvices;
