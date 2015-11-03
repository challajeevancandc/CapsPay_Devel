/**
 * setup min-call-setup model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.MinCallSetUp', {
	extend : 'Ext.data.Model',
	idProperty : 'hgMinCallAssignmentId',
	fields : [
			{
				name : 'hgMinCallAssignmentId',
				type : 'int'
			},
			{
				name : 'contractId',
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
				name : 'scheduleName',
				type : 'string'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'projectSpecialRule',
				type : 'string'
			},
			{
				name : 'projectCategory',
				type : 'string'
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'prod',
				type : 'string'
			},
			{
				name : 'dayType',
				type : 'string'
			},
			{
				name : 'dayNumber',
				type : 'string'
			},
			{
				name : 'dayOfWeek',
				type : 'string'
			},
			{
				name : 'numberOfDaysWorked',
				type : 'int'
			},
			{
				name : 'minimumCallHours',
				type : 'float'
			},
			{
				name : 'rpvMinimumCallHours',
				type : 'float'
			},
			{
				name : 'rpvMinimumCallMult',
				type : 'int'
			},
			{
				name : 'unionContractId',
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
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});