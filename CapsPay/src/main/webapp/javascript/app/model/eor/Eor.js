/**
 * Eor model
 * @author svangara
 */

Ext.define('CapsPay.model.eor.Eor',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'corpCode'},
	        {name:'corpName'},
	        {name:'accountmateDb'},
	        {name:'deleted'},
	        {name:'updateCount'},
	        {name:'updateUser'}
	        ]
});