/**
 * setup min-call-setup model
 *
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.MinCallSetUp', {
    extend: 'Ext.data.Model',
    idProperty: 'minimumCallSetupId',
    fields: [{
        name: 'minimumCallSetupId',
        type: 'int'
    }, {
        name: 'contractId',
        type: 'int'
    }, {
        name: 'unionId',
        type: 'string'
    }, {
        name: 'scheduleCode',
        type: 'string'
    }, {
        name: 'scheduleName',
        type: 'string'
    }, {
        name: 'occupationCode',
        type: 'string'
    }, {
        name: 'budget',
        type: 'string'
    }, {
        name: 'budgetTypeId',
        type: 'int'
    }, {
        name: 'projectSpecialRule',
        type: 'string'
    }, {
        name: 'projectSpecialRuleId',
        type: 'int'
    }, {
        name: 'projectCategory',
        type: 'string'
    }, {
        name: 'projectCategoryId',
        type: 'int'
    }, {
        name: 'workZone',
        type: 'string'
    }, {
        name: 'prod',
        type: 'string'
    }, {
        name: 'dayType',
        type: 'string'
    }, {
        name: 'dayNumber',
        type: 'string'
    }, {
        name: 'dayOfWeek',
        type: 'string'
    }, {
        name: 'numberOfDaysWorked',
        type: 'int'
    }, {
        name: 'minimumCallHours',
        type: 'float'
    }, {
        name: 'rpvMinimumCallHours',
        type: 'float'
    }, {
        name: 'rpvMinimumCallMult',
        type: 'int'
    }, {
        name: 'contractUnionId',
        type: 'int'
    }, {
        name: 'contractUnionScheduleId',
        type: 'int'
    }, {
        name: 'contractUnionScheduleOccupationId',
        type: 'int'
    }, {
        name: 'updateCount',
        type: 'int'
    }, {
        name: 'updateUser',
        type: 'int'
    }, {
        name: 'userId',
        type: 'string'
    }, {
        name: 'deleted',
        type: 'int'
    }, {
        name: 'updateDatetime',
        type: 'date',
        convert: function (v, record) {
            return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
        }
    }, {
        name: 'workHoursMoreThan',
        type: 'float',
        defaultValue: 0.00
    },
    {
        name: 'minCall',
        type: 'float',
        defaultValue: 0.00
    }]
});