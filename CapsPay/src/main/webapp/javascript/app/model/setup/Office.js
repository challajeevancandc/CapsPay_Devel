/**
 * setup office model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Office', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'officeAbrev'
			},
			{
				name : 'officeName'
			},
			{
				name : 'virtualOffice'
			},
			{
				name : 'city'
			},
			{
				name : 'state'
			},
			{
				name : 'zip'
			},
			{
				name : 'country'
			},
			{
				name : 'phone'
			},
			{
				name : 'fax'
			},
			{
				name : 'email'
			},
			{
				name : 'line1'
			},
			{
				name : 'line2'
			},
			{
				name : 'checkMemo'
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
			},
			{
				name : 'processCenterName',
				type : 'string',
				convert : function(v, record) {
					return record.get('officeName') + ' - '
							+ record.get('officeAbrev')
				}
			} ]

});