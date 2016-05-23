Ext.define('CapsPay.model.project.LookupEmployee', {
	extend : 'Ext.data.Model',
//	idProperty : 'projectEmployeeId',
	fields : [
			/* Project Employees model for grid store */
			{
				name : 'projectEmployeeId',
				type : 'int'
			},
			{
				name : 'clientId',
				type : 'int'
			},
			{
				name : 'projectId',
				type : 'int'
			},
			{
				name : 'clientEmployeeId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'contractUnionId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			
			{
				name : 'unionId',
				type : 'string'
			},
			{
				name : 'scheduleCode',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			}
	]
});