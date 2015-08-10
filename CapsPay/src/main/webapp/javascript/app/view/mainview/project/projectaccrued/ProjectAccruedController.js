/**
* view controller of ProjectAccrued view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.projectaccrued.ProjectAccruedController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-projectaccrued-viewctrl',
    onPayoutBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation(
				'You must select a new payout batch in the header.',
				'Error', me.payout);
	}
});
