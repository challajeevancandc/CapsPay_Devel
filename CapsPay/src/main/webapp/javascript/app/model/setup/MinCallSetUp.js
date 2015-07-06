/**
 * setup min-call-setup model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.MinCallSetUp', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},

			{
				name : 'unionId'
			},
			{
				name : 'schedule'
			},
			{
				name : 'occCode'
			},
			{
				name : 'budget'
			},
			{
				name : 'specialRule'
			},
			{
				name : 'projectCategory'
			},
			{
				name : 'workZone'
			},
			{
				name : 'prod'
			},
			{
				name : 'dayType'
			},
			{
				name : 'dayNumber'
			},
			{
				name : 'dayOfWeek'
			},
			{
				name : 'numberOfDaysWorked'
			},
			{
				name : 'minCallHours'
			},
			{
				name : 'rpvMinCallHours'
			},
			{
				name : 'rpvMinCallMult'
			},
			{
				name : 'idContract'
			},

			{
				name : 'idUnionContract'
			},
			{
				name : 'idSchedule'
			},
			{
				name : 'idScheduleOccupation'
			},
			{
				name : 'sortOrder'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'deleted'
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