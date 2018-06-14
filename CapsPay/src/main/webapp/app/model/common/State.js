/**
 * State model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.common.State', {
	extend : 'Ext.data.Model',
	fields : [ {
		name : 'taxStateId',
		type : 'int'
	}, {
		name : 'name',
		type : 'string'
	}, {
		name : 'stateNum',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	} ]
});