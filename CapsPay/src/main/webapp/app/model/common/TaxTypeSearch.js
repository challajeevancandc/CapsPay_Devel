/**
 * Admin's common - TaxType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.common.TaxTypeSearch', {
	extend : 'Ext.data.Model',
	idProperty : 'taxTypeId',
	fields : [
			{
				name : 'taxTypeId',
				type : 'int'
			},
			{
				name : 'taxType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			}
			]

});