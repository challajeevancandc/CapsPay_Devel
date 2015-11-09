/**
 * Admin's common - Vendor model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.common.Vendor', {
	extend : 'Ext.data.Model',
	idProperty : 'vendorId',
	fields : [
			{
				name : 'vendorId',
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'vendorNumber',
				type : 'string'
			},
			{
				name : 'vendorName',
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
			},/*
			{
				name : 'isActive',
				type : 'int'
			},
			{
				name : 'deleted',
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
				name : 'createDatetime',
				type : 'date'
			}/*,
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDateTime), Helper.getDefaultDateTimeFormat());
				}
			} */]

});