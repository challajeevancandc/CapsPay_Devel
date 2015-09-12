/**
 * setup min-call-setup model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.MinCallSetUp', {
	extend : 'Ext.data.Model',
	idProperty : 'minimumCallSetUpId',
	fields : [
			{
				name : 'minimumCallSetUpId',
				type : 'int'
			},
			{
				name : 'contractId',
				type : 'int'
			},
			{
				name : 'unionId',
				type : 'int'
			},
			{
				name : 'schedule',
				type : 'string'
			},
			{
				name : 'occCode',
				type : 'string'
			},
			{
				name : 'budget',
				type : 'string'
			},
			{
				name : 'specialRule',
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
				type : 'float'
			},
			{
				name : 'unionContractId',
				type : 'int'
			},
			{
				name : 'scheduleId',
				type : 'int'
			},
			{
				name : 'scheduleOccupationId',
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
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});