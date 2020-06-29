Ext.define('CapsPay.model.rules.SOHRuleAssignment', {
	extend : 'Ext.data.Model',
	idProperty : 'sohRuleAssignmentId',
	fields : [
	/* SOHRuleAssignment model for grid store */
	{
		name : 'sohRuleAssignmentId',
		type : 'int'
	}, {
		name : 'sohRuleId',
		type : 'int'
	}, {
		name : 'ruleName',
		type : 'string'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'unionLocalId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleId',
		type : 'int'
	}, {
		name : 'scheduleName',
		type : 'string'
	}, {
		name : 'contractUnionScheduleOccupationId',
		type : 'int'
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'unionId',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'workState',
		type : 'string'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}]
});