/**
 * System's Non-Symmetry Tax Location model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.NonSymmetryTaxLocation', {
	extend : 'Ext.data.Model',
	idProperty : 'nonSymmetryTaxLocationId',
	fields : [
			{
				name : 'nonSymmetryTaxLocationId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'nonSymmetryTaxId',
				type : 'int'
			},
			{
				name : 'locationId',
				type : 'int'
			},
			{
				name : 'locationCode',
				type : 'string'
			},
			{
				name : 'taxTypeDescription',
				type : 'string'
			},
			{
				name : 'locationName',
				type : 'string'
			},
			{
				name : 'locationLevel',
				type : 'int'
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
				name :'updateUserId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});