/**
 * This is look up table model
 * @author kshahu
 */

Ext.define('CapsPay.model.system.StateMinWage',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'lookupId'},
	        {name:'lookupName'},
	        {name:'value'},
	        {name:'valueNumber'},
	        {name:'description'},
	        {name:'updateCount'}
	        ]
});