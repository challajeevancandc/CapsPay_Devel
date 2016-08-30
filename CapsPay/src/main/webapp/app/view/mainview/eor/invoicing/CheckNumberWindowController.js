/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.CheckNumberWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eor-invoicing-checknumberwindow-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	parentViewController : null,
	printJobs : [],
	selectedRecord : null,
	cmbCheckSortOrder : null,

	onSumbitBtnClick : function(btn) {
		var me = this;
		var checkNumberStart = me.lookupReference('checkNumberStart').getValue();
		var checkNumberStop = me.lookupReference('checkNumberStop').getValue();

		me.printJobs[0].firstCheckNumber = checkNumberStart;
		me.printJobs[0].lastCheckNumber = checkNumberStop;
		me.printJobs[0].isReprintChecks = 1;

		if (checkNumberStart == null) {
			Helper.showMessage('ERROR', 'Check number start must be a valid number!', me.getView(), Ext.MessageBox.ALERT);
			me.lookupReference('checkNumberStart').focus();
			return;
		}
		if (checkNumberStart > checkNumberStop) {
			Helper.showMessage('ERROR', 'Check number start must be greater than Check number stop!', me.getView(), Ext.MessageBox.ALERT);
			me.lookupReference('checkNumberStop').focus();
			return;
		}
		var fromCheckNumber = me.selectedRecord[0].get('fromCheckNumber');
		var toCheckNumber = me.selectedRecord[0].get('toCheckNumber');
		if (checkNumberStart < fromCheckNumber || checkNumberStart > toCheckNumber) {
			Helper.showMessage('ERROR', 'Check number start is not in range of the check numbers for this invoice group!', me.getView(), Ext.MessageBox.ALERT);
			me.lookupReference('checkNumberStart').focus();
			return;
		}
		if (checkNumberStop < fromCheckNumber || checkNumberStop > toCheckNumber) {
			Helper.showMessage('ERROR', 'Check number stop is not in range of the check numbers for this invoice group!', me.getView(), Ext.MessageBox.ALERT);
			me.lookupReference('checkNumberStop').focus();
			return;
		}
		me.getView().destroy();
		me.parentViewController.enableDisablebuttons();
		Helper.showMessage('Printing', 'This Reprint check has been submitted for printing.', null, Ext.MessageBox.ALERT);
		// write Ajay request
		me.sendAjaxRequest('gtnController/printChecks', me.printJobs);
	},
	sendAjaxRequest : function(serviceUrl, printJobs) {
		var me = this;
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url : 'gtnController/printChecks',
			timeout : 600000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : printJobs,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result) {
						me.parentViewController.onRefreshBtnClick();
						var msg = 'Check Print has been submitted for check numbers ' + result[0].firstCheckNumber + ' through ' + result[0].lastCheckNumber + ' for Invoice Group #' + result[0].invoiceGroupId;
						Helper.showMessage('Printing', msg, null, Ext.MessageBox.ALERT);
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}

});
