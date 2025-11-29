"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.UpdateSavingGoalDto = void 0;
const mapped_types_1 = require("@nestjs/mapped-types");
const create_saving_goal_dto_1 = require("./create-saving-goal.dto");
class UpdateSavingGoalDto extends (0, mapped_types_1.PartialType)(create_saving_goal_dto_1.CreateSavingGoalDto) {
}
exports.UpdateSavingGoalDto = UpdateSavingGoalDto;
//# sourceMappingURL=update-saving-goal.dto.js.map