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
				name : 'unionLocalId',
				type : 'int'
			},
			{
				name : 'eorEmployeeId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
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
			},			
			{
				name : 'contractName',
				type : 'string'
			},
			{
				name : 'ssn',
				type : 'string'
			},
			{
				name : 'firstName',
				type : 'string'
			},			
			{
				name : 'lastName',
				type : 'string'
			},
			{
				name : 'sorter',
				type : 'int'
			},
			{
				name : 'isDifferentProject',
				type : 'int'
			}
	]
});