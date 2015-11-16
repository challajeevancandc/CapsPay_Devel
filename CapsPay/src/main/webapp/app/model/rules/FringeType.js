/**
 * FringeType model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.rules.FringeType', {
	extend : 'Ext.data.Model',
	idProperty :'fringeTypeId',
	fields : [
			{
				name : 'fringeTypeId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'fringeType',
				type : 'string'
			},
			{
				name : 'fringeSubType',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'liableGLAccount',
				type : 'string'
			},
			{
				name : 'printOrder',
				type : 'int'
			},
			{
				name : 'calcOrder',
				type : 'int'
			},
			{
				name : 'isHoliday',
				type : 'int'
			},
			{
				name : 'isVacation',
				type : 'int'
			},
			{
				name : 'isPension',
				type : 'int'
			},
			{
				name : 'isWelfare',
				type : 'int'
			},
			{
				name : 'isAnnuity',
				type : 'int'
			},
			{
				name : 'is401k',
				type : 'int'
			},
			{
				name : 'tk1Val',
				type : 'string'
			},
			{
				name : 'tk2Val',
				type : 'string'
			},
			{
				name : 'tk3Val',
				type : 'string'
			},
			{
				name : 'tk4Val',
				type : 'string'
			},
			{
				name : 'tk5Val',
				type : 'string'
			},
			{
				name : 'tk6Val',
				type : 'string'
			},
			{
				name : 'tk7Val',
				type : 'string'
			},
			{
				name : 'tk8Val',
				type : 'string'
			},
			{
				name : 'tk9Val',
				type : 'string'
			},
			{
				name : 'tk10Val',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'fringeTypes',
				type : 'string',
				convert : function(v, record) {
					return record.get('fringeType') + ' - ' + record.get('fringeSubType');
				}
			}
			]
});