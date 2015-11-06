/**
 * setup holiday date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.HolidayDate', {
	extend : 'Ext.data.Model',
	idProperty : 'holidayDateId',
	fields : [
			{
				name : 'holidayDateId',
				type : 'int'
			},
			{
				name : 'holidayOrder',
				type : 'string'
			},
			{
				name : 'holidayName',
				type : 'string'
			},
			{
				name : 'holidayDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.holidayDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'holidayDefinitionId',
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
				name : 'updateCount',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});