/**
 * setup min-call-setup model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.MinCallSetUp', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'idContract',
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
				name : 'minCallHours',
				type : 'float'
			},
			{
				name : 'rpvMinCallHours',
				type : 'float'
			},
			{
				name : 'rpvMinCallMult',
				type : 'float'
			},
			{
				name : 'idUnionContract',
				type : 'int'
			},
			{
				name : 'idSchedule',
				type : 'int'
			},
			{
				name : 'idScheduleOccupation',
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