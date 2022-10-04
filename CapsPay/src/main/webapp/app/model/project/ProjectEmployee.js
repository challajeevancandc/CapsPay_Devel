Ext.define('CapsPay.model.project.ProjectEmployee', {
	extend : 'Ext.data.Model',
	idProperty : 'projectEmployeeId',
	fields : [
	/* Project Employees model for grid store */
	{
		name : 'projectEmployeeId',
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'batchId',
		type : 'int'
	}, {
		name : 'clientEmployeeId',
		type : 'int'
	}, {
		name : 'contractId',
		type : 'int'
	}, {
		name : 'contractUnionId',
		type : 'int'
	}, {
		name : 'contractUnionScheduleId',
		type : 'int'
	}, {
		name : 'hireLocationId',
		type : 'int'
	}, {
		name : 'workersCompensationType',
		type : 'string'
	}, {
		name : 'isOnProducerWeek',
		type : 'int'
	}, {
		name : 'isOvertimeExempt',
		type : 'int'
	}, {
		name : 'isRestrictTo8PerDay',
		type : 'int'
	}, {
		name : 'isAllowPayBelowScale',
		type : 'int'
	}, {
		name : 'accrualPaidUnworkedHol',
		type : 'float'
	}, {
		name : 'departmentId',
		type : 'int'
	}, {
		name : 'amDepartment',
		type : 'string'
	}, {
		name : 'cardNumber',
		type : 'string'
	}, {
		name : 'isActive',
		type : 'int'
	}, {
		name : 'isPayExpenseSepCheck',
		type : 'int'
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
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	},

	{
		name : 'unionId',
		type : 'string'
	}, {
		name : 'scheduleCode',
		type : 'string'
	}, {
		name : 'occupationCode',
		type : 'string'
	}, {
		name : 'notes',
		type : 'string'
	},
	{
		name : 'isPayToAgent',
		type : 'string'
	},
	{
		name : 'agentId',
		type : 'string'
	},
	{
		name : 'agentNum',
		type : 'string'
	},
	{
		name : 'employeeType',
		type : 'string'
	},
	{
		name : 'corporationName',
		type : 'string'
	},
	]
/*
 * , hasMany : 'CapsPay.model.project.ProjectEmployeeOccupation'
 */

});