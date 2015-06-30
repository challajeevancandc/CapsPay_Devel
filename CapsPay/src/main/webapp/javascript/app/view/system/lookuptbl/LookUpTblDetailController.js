/**
 * This is look up table view controller
 * put all handler or listeners login here
 * @author kshahu
 */
Ext.define('CapsPay.view.system.lookuptbl.LookUpTblDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	//mixins:['CapsPay.util.CommonToolbarFn'],
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.lookuptblctrl'
	
});
