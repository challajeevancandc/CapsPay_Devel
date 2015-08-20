/**
 * setup holiday date model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.HolidayDate', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'holidayCode',
				type : 'string'
			},
			{
				name : 'holidayName',
				type : 'string'
			},
			{
				name : 'holidayDate',
				type : 'date'
			},
			{
				name : 'idHolidayDef',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			} ]

});