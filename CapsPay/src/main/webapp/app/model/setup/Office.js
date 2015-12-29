/**
 * setup office model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Office', {
	extend : 'Ext.data.Model',
	idProperty : 'officeId',
	fields : [
			{
				name : 'officeId',
				type : 'int'
			},
			{
				name : 'officeAbbreviation',
				type : 'string'
			},
			{
				name : 'officeName',
				type : 'string'
			},
			{
				name : 'isVirtualOffice',
				type : 'int'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'phone',
				type : 'string'
			},
			{
				name : 'fax',
				type : 'string'
			},
			{
				name : 'email',
				type : 'string'
			},
			{
				name : 'addressLine1',
				type : 'string'
			},
			{
				name : 'addressLine2',
				type : 'string'
			},
			{
				name : 'checkMemo',
				type : 'string'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			{
				name : 'processCenterName',
				type : 'string'/*,
				convert : function(v, record) {
					return record.get('officeAbbreviation') + ' - '+ record.get('officeName');
				}*/
			} ]

});