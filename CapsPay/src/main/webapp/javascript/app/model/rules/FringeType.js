/**
 * FringeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'fringeType'
			},
			{
				name : 'fringeSubType'
			},
			{
				name : 'description'
			},
			{
				name : 'liaGLAcct'
			},
			{
				name : 'printOrder'
			},
			{
				name : 'calcOrder'
			},
			{
				name : 'isHoliday'
			},
			{
				name : 'isVacation'
			},
			{
				name : 'isPension'
			},
			{
				name : 'isWelfare'
			},
			{
				name : 'isAnnuity'
			},
			{
				name : 'is401k'
			},
			{
				name : 'tk1Val'
			},
			{
				name : 'tk2Val'
			},
			{
				name : 'tk3Val'
			},
			{
				name : 'tk4Val'
			},
			{
				name : 'tk5Val'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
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
				name : 'updateUser'
			},
			{
				name : 'fringeTypes',
				type : 'string',
				convert : function(v, record) {
					return record.get('fringeType') + ' - '
							+ record.get('fringeSubType');
				}
			}]
});