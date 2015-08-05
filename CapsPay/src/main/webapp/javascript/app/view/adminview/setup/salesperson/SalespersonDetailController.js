/**
 * view controller of setup's salesperson detail view
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.setup.salesperson.SalespersonDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-salesperson-viewctrl'
		
});
