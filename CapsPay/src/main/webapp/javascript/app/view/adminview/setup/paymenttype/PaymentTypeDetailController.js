/**
 * Admin's setup - PaymentType detail view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.paymenttype.PaymentTypeDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.setup-paymenttypedetail-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]
});
