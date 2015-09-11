/**
 * setup Signatory Maintenance model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.setup.SignatoryMaintenance', {
	extend : 'Ext.data.Model',
	idProperty : 'signatoryId',
	fields : [
			{
				name : 'signatoryId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'signatoryNumber',
				type : 'string'
			},
			{
				name : 'signatoryName',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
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
				name : 'phone1',
				type : 'string'
			},
			{
				name : 'phone2',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'createDateTime',
				type : 'date'
			} ]

});