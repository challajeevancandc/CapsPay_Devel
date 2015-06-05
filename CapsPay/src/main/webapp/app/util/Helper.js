/**
 * This singleton class is used to provide some variable value throughout application like global variable
 * @author kshahu
 */

Ext.define('CapsPay.util.Helper',{
	singleton:true,
	config:{
		servicePath:'resources/data/'
	},
	constructor:function(config){
		this.initConfig(config);
		
	}
	
});