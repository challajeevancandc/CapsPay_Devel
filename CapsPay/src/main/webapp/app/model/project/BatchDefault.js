/**
 * project - Batches model
 * 
 * @author svangara
 */

Ext.define('CapsPay.model.project.BatchDefault', {
	extend : 'Ext.data.Model',
	idProperty : 'batchDefaultId',
	fields : [
			{
				name : 'batchDefaultId',
				type : 'int'
			},
			{
				name : 'batchId' ,// idbatch //BatchNum
				type : 'int'
			},
			{
				name : 'shootDate',
				type : 'string'/*,
				dateFormat : 'm/d/Y - D'*/
			},
			{
				name : 'workZone',
				type : 'string'
			},
			{
				name : 'crewCallTime',
				type : 'float'
			},
			{
				name : 'isNdbFlag',
				type : 'bool'
			},
			{
				name : 'isWalkingMeal',
				type : 'bool'
			},
			{
				name : 'isGraceMeal1',
				type : 'bool'
			},
			{
				name : 'isGraceMeal2',
				type : 'bool'
			},
			{
				name : 'isGraceWrap' ,
				type : 'bool'
			},
			{
				name : 'timeIn',
				type : 'float'
			},
			{
				name : 'timeM1Out',
				type : 'float'
			},
			{
				name : 'timeM1In',
				type : 'float'
			},
			{
				name : 'timeOut',
				type : 'float'
			},
			{
				name : 'tk1Value' ,
				type : 'string'
			},
			{
				name : 'tk2Value' ,
				type : 'string'
			},
			{
				name : 'tk3Value' ,
				type : 'string'
			},
			{
				name : 'tk4Value' ,
				type : 'string'
			},
			{
				name : 'tk5Value' ,
				type : 'string'
			},
			{
				name : 'tk6Value' ,
				type : 'string'
			},
			{
				name : 'tk7Value' ,
				type : 'string'
			},
			{
				name : 'tk8Value' ,
				type : 'string'
			},
			{
				name : 'tk9Value' ,
				type : 'string'
			},
			{
				name : 'tk10Value' ,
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}]

});