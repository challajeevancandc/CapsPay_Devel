/**
 * This is Other Pay Def model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.system.OtherPayDefinition', {
	extend : 'Ext.data.Model',
	idProperty : 'otherPayDefinitionId',
	fields : [
			{
				name : 'otherPayDefinitionId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'otherPayCode',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'amPayCode',
				type : 'string'
			},
			{
				name : 'scaleRate',
				type : 'float'
			},
			{
				name : 'isAffectsOtRate',
				type : 'int'
			},
			{
				name : 'isPayUsingOccScaleRate',
				type : 'int'
			},
			{
				name : 'isSupplementalPay',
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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}/*,
			 Other Pay Scale Rate Details 
			{
				name : 'contractId',
				type : 'int'
			}, {
				name : 'contractScaleRate',
				type : 'float'
			}, {
				name : 'isAffectsOtRate',
				type : 'int'
			}*/ ]
});