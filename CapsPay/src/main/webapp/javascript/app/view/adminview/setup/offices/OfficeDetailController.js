/**
 * view controller of setup's office detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.offices.OfficeDetailController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.setup-office-viewctrl'
});
