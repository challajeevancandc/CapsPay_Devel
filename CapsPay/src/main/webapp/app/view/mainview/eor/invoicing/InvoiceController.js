Ext.define('CapsPay.view.mainview.eor.invoicing.InvoiceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-invoice-viewctrl',
	requires : ['CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.eor.errorwin.ErrorWin', 'CapsPay.model.eor.GtnMessage', 'CapsPay.view.mainview.eor.invoicing.RegenerateReportWindow', 'CapsPay.view.mainview.eor.invoicing.CheckNumberWindow',
			'CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindow', 'CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindow'],
	isFinalize : 0,
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			var count = me.lookupReference('invoiceGroupListGrid').getSelection().length;
			var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
			if (selectedRecord.getData().isOnHold == 1) {
				me.lookupReference('holdFromGLBtn').setText('Release Hold');
			} else {
				me.lookupReference('holdFromGLBtn').setText('Hold from GL');
			}
			                
			if (count == 1) {
				// to enable buttons on record selection
				me.enableDisablebuttons(me.lookupReference('invoiceGroupListGrid').getSelection()[0]);
				var invoiceGroupStatus = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupStatus;
				if (invoiceGroupStatus.toUpperCase() == 'SENT TO GL') {
					me.lookupReference('btnUnFinalize').disable();
					me.lookupReference('btnAujustTaxes').disable();
					me.lookupReference('btnAujustDeductions').disable();
					me.lookupReference('btnAdjustBilling').disable();
					//me.lookupReference('btnUploadInvoice').disable();
					me.lookupReference('btnNotes').enable();
					me.lookupReference('btnExportPayrollUploads').enable();
					if(Helper.getLoginData() && Helper.getLoginData().invPushToFMS == true){
						me.lookupReference('uploadFileRef').enable();
					} else {
						me.lookupReference('uploadFileRef').disable();
					}
					me.lookupReference('holdFromGLBtn').disable();
					
				}else{
					me.lookupReference('btnExportPayrollUploads').disable();
				}

				if (invoiceGroupStatus.toUpperCase() == 'RUNNING') {
					me.enableDisablebuttons(null);
				}
				if (invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp') {
					if(selectedRecord.data.ddEffectiveDate == null || selectedRecord.data.ddEffectiveDate == "") {
						me.lookupReference('ddEffectiveDate').setValue(Ext.Date.add(new Date(), Ext.Date.DAY, 1));
					} else  {
						me.lookupReference('ddEffectiveDate').setValue(selectedRecord.data.ddEffectiveDate);
					}
					me.lookupReference('btnAddDDEffectiveDate').enable();
				} else {
					me.lookupReference('btnAddDDEffectiveDate').disable();
					if(selectedRecord.data.ddEffectiveDate != null && selectedRecord.data.ddEffectiveDate != "") {
						me.lookupReference('ddEffectiveDate').setValue(selectedRecord.data.ddEffectiveDate);
					}
				}
				me.lookupReference('checkPrintDate').setValue(selectedRecord.data.checkPrintDate);
				if (invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp') {
					me.lookupReference('holdFromGLBtn').enable();
				} else {
					me.lookupReference('holdFromGLBtn').disable();
				}
				var officeId = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().officeId;
				var checkPrinterStore = me.getStore('checkPrinterList');
				checkPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'checkPrinter'
				});
				checkPrinterStore.load();

				var reportPrinterStore = me.getStore('reportPrinterList');
				reportPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'reportPrinter'
				});
				reportPrinterStore.load();

				var invoiceGroupData = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData();
				var achDebitBtn = me.lookupReference('achDebitBtn');
				var achDebitApprovedBtn = me.lookupReference('achDebitApprovedBtn');
				var achDebitNoteBtn = me.lookupReference('achDebitNoteBtn');
				var approvedUserId = me.lookupReference('approvedUserId');
				var approvedDate = me.lookupReference('approvedDate');
				var isAchDebitAuth = Permission.isUserAuthorized("ACHDebit", null);
				var isAchDebitApprovedAuth = Permission.isUserAuthorized("ACHDebitApproval", null);
				var achDebitBtnUnclick = me.lookupReference('achDebitBtnUnclick');
								if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 
						&& invoiceGroupData.isAchDebit != 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' 
							&& invoiceGroupStatus != 'Sent to GL') {
					achDebitBtn.enable();
				} else {
					achDebitBtn.disable();
				}
				
				if(Permission.getIsMasterAdmin() 
						&& invoiceGroupData.isAchDebit == 1 
						&& invoiceGroupStatus != 'Sent to GL'
						&& invoiceGroupData.isInvoiceLockedForACHDebit == 0
						&& Helper.checkTimeBefore430(invoiceGroupData.achDebitDate) == true) {
					achDebitBtnUnclick.enable();
				} else {
					if(Permission.getIsMasterAdmin()) {
						achDebitBtnUnclick.disable();
					} else {
						achDebitBtnUnclick.hide();
					}
				}

				if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupData.isAchDebitApproved != 1) {
					achDebitApprovedBtn.enable();
				} else {
					achDebitApprovedBtn.disable();
				}

				if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else {
					achDebitNoteBtn.disable();
				}

				if (invoiceGroupData.isAchDebitApproved == 1) {
					approvedUserId.setValue(invoiceGroupData.achDebitApprovedByUser);
					approvedDate.setValue(Ext.util.Format.date(new Date(invoiceGroupData.achDebitApprovedDate), Helper.getDefaultDateTimeFormat()));
					approvedUserId.show();
					approvedDate.show();
				} else {
					approvedUserId.setValue('');
					approvedDate.setValue('');
					approvedUserId.hide();
					approvedDate.hide();
				}
				
				if (!Permission.getIsMasterAdmin() && invoiceGroupData.isInvoiceLockedForACHDebit == 1 
						&& (invoiceGroupStatus == 'Processed' || invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp')) {
					me.lookupReference('btnUnFinalize').disable();
				} else {
					me.lookupReference('btnUnFinalize').enable();
				}
				if( selectedRecord.data.isAutoMode == 'Y'  || invoiceGroupStatus.toUpperCase() == 'ERRORED'   ||  invoiceGroupStatus.toUpperCase()  == "QUEUE" || selectedRecord.data.approvalStatus == 'Approved'
				    || invoiceGroupStatus == 'Processed-cp(H)'|| invoiceGroupStatus.toUpperCase() == "RUNNING"  || selectedRecord.data.batchType  == "Reissue-Checks"){
				    me.lookupReference('approvebtn').disable();					
				}else{
				    me.lookupReference('approvebtn').enable();
				}

			} else if (count == 0) {
				me.enableDisablebuttons(null);
				me.lookupReference('approvebtn').disable();
				me.lookupReference('btnExportPayrollUploads').disable();
			} else {
				var invoiceGroupStatus = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupStatus;
				me.lookupReference('uploadFileRef').disable();
				if (invoiceGroupStatus == 'Sent to GL') {
					me.lookupReference('btnUnFinalize').disable();
					me.lookupReference('btnExportPayrollUploads').enable();
				} else {
					me.lookupReference('btnUnFinalize').enable();
					me.lookupReference('btnExportPayrollUploads').disable();
				}
				me.lookupReference('approvebtn').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAujustDeductions').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				me.lookupReference('btnShowErrorWarnings').disable();
				me.lookupReference('achDebitBtn').disable();
				me.lookupReference('achDebitApprovedBtn').disable();
				me.lookupReference('achDebitNoteBtn').disable();
				me.lookupReference('btnRemapFringes').disable();
				me.lookupReference('btnAddDDEffectiveDate').enable();
				me.lookupReference('btnInvSaveAuto').enable();
				//me.lookupReference('btnUploadInvoice').disable();
				if(!Permission.getIsMasterAdmin()){
					me.lookupReference('achDebitBtnUnclick').hide();
				} else {
					me.lookupReference('achDebitBtnUnclick').disable();
					}
			}

			var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
			if (!Permission.isUserAuthorized("InvoiceAllowOutstandingAmountCheckPrinting", null)) {
				for (var i = 0; i < selectedRecord.length; i++ ) {
					if (selectedRecord[i].get('hasOutstandingBalance') == 1) {
						me.lookupReference('btnPrintChecks').disable();
					}
				}
			}
			
			if (!Permission.getIsMasterAdmin()) {
				for (var i = 0; i < selectedRecord.length; i++ ) {
					if (selectedRecord[i].get('isInvoiceLockedForACHDebit') == 1 
							&& (selectedRecord[i].get('invoiceGroupStatus') == 'Processed' 
								|| selectedRecord[i].get('invoiceGroupStatus') == 'Processed-cp(H)'
								|| selectedRecord[i].get('invoiceGroupStatus') == 'Processed-cp')) {
						me.lookupReference('btnUnFinalize').disable();
					}
				}
			}
			
			for (var i = 0; i < selectedRecord.length; i++ ) {
				if (selectedRecord[i].get('isChecksPrinted') == 0 
						&& (selectedRecord[i].get('invoiceGroupStatus') == 'Processed'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Running'
			          ||  selectedRecord[i].get('invoiceGroupStatus') == 'Errored') ){
					me.lookupReference('btnAddDDEffectiveDate').disable();
				}
				if (selectedRecord[i].get('isChecksPrinted') == 1 
						&& (selectedRecord[i].get('invoiceGroupStatus') == 'Running-cp(H)'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Running-cp'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Sent to GL')) {
					me.lookupReference('btnAddDDEffectiveDate').disable();
				}
				if (selectedRecord[i].get('invoiceGroupStatus') == 'Errored'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Sent to GL') {
					me.lookupReference('btnUploadInvoice').disable();
				}
				var selectedData = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
				if(selectedData && selectedData.length > 1) {
    				me.enableDisablebuttons(null);
					me.lookupReference('btnUnFinalize').enable();
					me.lookupReference('btnRegenerateReports').enable();
					me.lookupReference('btnPrintReports').enable();
                 	me.lookupReference('btnExportReports').enable();
                 	me.lookupReference('btnPrintChecks').enable();
					me.lookupReference('btnInvSaveAuto').enable();
    			}

           		if(selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP(H)'){
					me.lookupReference('holdFromGLBtn').enable();
				}
				else{
					me.lookupReference('holdFromGLBtn').disable();
				}
				
				if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "RUNNING" || selectedRecord[i].get('invoiceGroupStatus').toUpperCase().toUpperCase() == "QUEUE" ||
					selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "RUNNING-CP(H)" || selectedRecord[i].get('invoiceGroupStatus').toUpperCase().toUpperCase() == "RUNNING-CP" || selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "ERRORED") {
					me.lookupReference('btnUploadInvoice').disable();
					me.lookupReference('btnInvSaveAuto').disable();
					me.lookupReference('btnRegenerateReports').disable();
					me.lookupReference('btnInvoiceDisplayReports').disable();
				}
				else{
					me.lookupReference('btnUploadInvoice').enable();
					me.lookupReference('btnInvoiceDisplayReports').enable();
				}
			}
			var status;
			for (var i = 0; i < selectedRecord.length; i++ ) {
				status = selectedRecord[0].get('invoiceGroupStatus').toUpperCase();
				if(status != selectedRecord[i].get('invoiceGroupStatus').toUpperCase()){
					me.lookupReference('btnPrintChecks').disable();
				}else if(status == 'READY TO PRINT' || status == 'PROCESSED-CP(H)' 
						|| selectedRecord[0].get('invoiceGroupStatus') == 'Sent to GL'){
					me.lookupReference('btnInvSaveAuto').disable();
					if (status == 'READY TO PRINT'
						 ||(selectedRecord[i].get('isAutoMode').toUpperCase()=='Y' && status == 'PROCESSED-CP(H)')) {					
					me.lookupReference('cmbBankName').disable();
					}
					else {
					me.lookupReference('cmbBankName').enable();
					}
				} else {
					me.lookupReference('cmbBankName').enable();
					}	
			}
		}
	},

	enableDisbleAfterTriggerFinish  : function(invoiceView){
		
		var me = this;
		var invoiceController = invoiceView.getController('main-eor-invoice-viewctrl');
		var invoiceGroupListGrid = invoiceView.down('#invoiceGroupListGridItemId');
		var invoiceRefs = invoiceView.getController().getReferences();
		var selectedRecord =  invoiceGroupListGrid.getSelection()[0];
		
		if (selectedRecord != undefined && selectedRecord.getData() != null) {
			var count = invoiceGroupListGrid.getSelection().length;
			var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
			if (selectedRecord.getData().isOnHold == 1) {
				invoiceRefs.holdFromGLBtn.setText('Release Hold');
			} else {
				invoiceRefs.holdFromGLBtn.setText('Hold from GL');
			}
			if (count == 1) {
				// to enable buttons on record selection
				invoiceController.enableDisablebuttons(selectedRecord);
				
				var invoiceGroupStatus = invoiceGroupListGrid.getSelection()[0].getData().invoiceGroupStatus;
				if (invoiceGroupStatus == 'Sent to GL') {
					invoiceRefs.btnUnFinalize.disable();
					invoiceRefs.btnAujustTaxes.disable();
					invoiceRefs.btnAujustDeductions.disable();
					invoiceRefs.btnAdjustBilling.disable();
					invoiceRefs.btnNotes.enable();
					if(Helper.getLoginData() && Helper.getLoginData().invPushToFMS == true){
						invoiceRefs.uploadFileRef.enable();
					} else {
						invoiceRefs.uploadFileRef.disable();
					}
					invoiceRefs.holdFromGLBtn.disable();
				}
				if (invoiceGroupStatus.toUpperCase() == 'RUNNING') {
					invoiceController.enableDisablebuttons(null);
				}
					if (invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp') {
						if(selectedRecord.data.ddEffectiveDate == null || selectedRecord.data.ddEffectiveDate == "") {
							invoiceRefs.ddEffectiveDate.setValue(Ext.Date.add(new Date(), Ext.Date.DAY, 1));
						} else  {
							invoiceRefs.ddEffectiveDate.setValue(selectedRecord.data.ddEffectiveDate);
						}
						invoiceRefs.btnAddDDEffectiveDate.enable();
					} else {
						invoiceRefs.btnAddDDEffectiveDate.disable();
						if(selectedRecord.data.ddEffectiveDate != null && selectedRecord.data.ddEffectiveDate != "") {
							invoiceRefs.ddEffectiveDate.setValue(selectedRecord.data.ddEffectiveDate);
						}
					}
				if (invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp') {
					invoiceRefs.holdFromGLBtn.enable();
				} else {
					invoiceRefs.holdFromGLBtn.disable();
				}
				/*var officeId = invoiceGroupListGrid.getSelection()[0].getData().officeId;
				var checkPrinterStore = invoiceGroupListGrid.getStore('checkPrinterList');
				checkPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'checkPrinter'
				});
				checkPrinterStore.load();

				var reportPrinterStore = invoiceGroupListGrid.getStore('reportPrinterList');
				reportPrinterStore.getProxy().setExtraParams({
					'officeId' : officeId,
					'printerType' : 'reportPrinter'
				});
				reportPrinterStore.load();*/

				var invoiceGroupData = invoiceGroupListGrid.getSelection()[0].getData();
				var achDebitBtn = invoiceRefs.achDebitBtn;
				var achDebitApprovedBtn = invoiceRefs.achDebitApprovedBtn;
				var achDebitNoteBtn = invoiceRefs.achDebitNoteBtn;
				var approvedUserId = invoiceRefs.approvedUserId;
				var approvedDate = invoiceRefs.approvedDate;
				var isAchDebitAuth = Permission.isUserAuthorized("ACHDebit", null);
				var isAchDebitApprovedAuth = Permission.isUserAuthorized("ACHDebitApproval", null);
				var achDebitBtnUnclick = invoiceRefs.achDebitBtnUnclick;
				if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 
						&& invoiceGroupData.isAchDebit != 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' 
							&& invoiceGroupStatus != 'Sent to GL') {
					achDebitBtn.enable();
				} else {
					achDebitBtn.disable();
				}
				
				if(Permission.getIsMasterAdmin() 
						&& invoiceGroupData.isAchDebit == 1 
						&& invoiceGroupStatus != 'Sent to GL'
						&& invoiceGroupData.isInvoiceLockedForACHDebit == 0
						&& Helper.checkTimeBefore430(invoiceGroupData.achDebitDate) == true
	                 ) {
					achDebitBtnUnclick.enable();
				} else {
					if(Permission.getIsMasterAdmin()) {
						achDebitBtnUnclick.disable();
					} else {
						achDebitBtnUnclick.hide();
					}
				}

				if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupData.isAchDebitApproved != 1) {
					achDebitApprovedBtn.enable();
				} else {
					achDebitApprovedBtn.disable();
				}

				if (isAchDebitAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else if (isAchDebitApprovedAuth && invoiceGroupData.isCodAchClient == 1 && invoiceGroupData.isAchDebit == 1 && invoiceGroupStatus.toUpperCase() != 'ERRORED' && invoiceGroupStatus != 'Sent to GL') {
					achDebitNoteBtn.enable();
				} else {
					achDebitNoteBtn.disable();
				}

				if (invoiceGroupData.isAchDebitApproved == 1) {
					approvedUserId.setValue(invoiceGroupData.achDebitApprovedByUser);
					approvedDate.setValue(Ext.util.Format.date(new Date(invoiceGroupData.achDebitApprovedDate), Helper.getDefaultDateTimeFormat()));
					approvedUserId.show();
					approvedDate.show();
				} else {
					approvedUserId.setValue('');
					approvedDate.setValue('');
					approvedUserId.hide();
					approvedDate.hide();
				}
				
				if (!Permission.getIsMasterAdmin() && invoiceGroupData.isInvoiceLockedForACHDebit == 1 
						&& (invoiceGroupStatus == 'Processed' || invoiceGroupStatus == 'Processed-cp(H)' || invoiceGroupStatus == 'Processed-cp')) {
					invoiceRefs.btnUnFinalize.disable();
				} else {
					invoiceRefs.btnUnFinalize.enable();
				}
			} else if (count == 0) {
				invoiceController.enableDisablebuttons(null);
			} else {
				var invoiceGroupStatus = invoiceGroupListGrid.getSelection()[0].getData().invoiceGroupStatus;
				invoiceRefs.uploadFileRef.disable();
				if (invoiceGroupStatus == 'Sent to GL') {
					invoiceRefs.btnUnFinalize.disable();
				} else {
					invoiceRefs.btnUnFinalize.enable();

				}
				invoiceRefs.btnRegenerateReports.enable();
				if (isRemapFringeAuth) {
					invoiceRefs.btnRemapFringes.enable();
				}
				invoiceRefs.btnAujustTaxes.disable();
				invoiceRefs.btnAujustDeductions.disable();
				invoiceRefs.btnAdjustBilling.disable();
				invoiceRefs.btnInvoiceDisplayReports.disable();
				invoiceRefs.btnPrintChecks.enable();
				invoiceRefs.btnPrintReports.enable();
				invoiceRefs.btnExportReports.enable();
				invoiceRefs.btnNotes.disable();
				invoiceRefs.btnShowErrorWarnings.disable();
				invoiceRefs.achDebitBtn.disable();
				invoiceRefs.achDebitApprovedBtn.disable();
				invoiceRefs.achDebitNoteBtn.disable();
				invoiceRefs.btnRemapFringes.disable();
				invoiceRefs.btnAddDDEffectiveDate.enable();
				if(!Permission.getIsMasterAdmin()){
					invoiceRefs.achDebitBtnUnclick.hide();
				} else {
					invoiceRefs.achDebitBtnUnclick.disable();
				}
			}

			var selectedRecord = invoiceGroupListGrid.getSelectionModel().getSelection();
			if (!Permission.isUserAuthorized("InvoiceAllowOutstandingAmountCheckPrinting", null)) {
				for (var i = 0; i < selectedRecord.length; i++ ) {
					if (selectedRecord[i].get('hasOutstandingBalance') == 1) {
						invoiceRefs.lookupReference('btnPrintChecks').disable();
					}
				}
			}
			
			if (!Permission.getIsMasterAdmin()) {
				for (var i = 0; i < selectedRecord.length; i++ ) {
					if (selectedRecord[i].get('isInvoiceLockedForACHDebit') == 1 
							&& (selectedRecord[i].get('invoiceGroupStatus') == 'Processed' 
								|| selectedRecord[i].get('invoiceGroupStatus') == 'Processed-cp(H)'
								|| selectedRecord[i].get('invoiceGroupStatus') == 'Processed-cp')) {
						invoiceRefs.btnUnFinalize.disable();
					}
				}
			}
			
			for (var i = 0; i < selectedRecord.length; i++ ) {
				if (selectedRecord[i].get('isChecksPrinted') == 0 
						&& (selectedRecord[i].get('invoiceGroupStatus') == 'Processed'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Running'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Errored')) {
					invoiceRefs.btnAddDDEffectiveDate.disable();
				}
				if (selectedRecord[i].get('isChecksPrinted') == 1 
						&& (selectedRecord[i].get('invoiceGroupStatus') == 'Running-cp(H)'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Running-cp'
						|| selectedRecord[i].get('invoiceGroupStatus') == 'Sent to GL')) {
					invoiceRefs.btnAddDDEffectiveDate.disable();
				}
			}
		}
	
	},
	

	onSelectInvoiceGridRow : function(model, record, index, eOpts) {
		/* Ext.Msg.alert('', "You've clicked " + index.toString()); */
	},

	onSelectedCheckBox : function(ct, column, e, t, eOpts) {
		var me = this;
		var isChecked = column.el.hasCls(Ext.baseCSSPrefix + 'grid-hd-checker-on');
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getStore();
		var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
		var holdGL = false;
		var releaseGL = false;
		var isAutoMatch;
		for (var i = 0; i < selectedRecord.getCount(); i++ ) {
			if (selectedRecord.getAt(i).get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP(H)') {
				releaseGL = true;
			} else if (selectedRecord.getAt(i).get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP') {
				holdGL = true;
			} else {
				holdGL = false;
				releaseGL = false;
				break;
			}
		}
		if (!isChecked) {
			if (releaseGL) {
				me.lookupReference('holdFromGLBtn').setText('Release Hold');
				me.lookupReference('holdFromGLBtn').enable();
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAujustDeductions').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				me.lookupReference('btnAddDDEffectiveDate').enable();
				me.lookupReference('btnExportPayrollUploads').enable();
			} else if (holdGL) {
				me.lookupReference('holdFromGLBtn').setText('Hold from GL');
				me.lookupReference('holdFromGLBtn').enable();
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAujustDeductions').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				me.lookupReference('btnAddDDEffectiveDate').enable();
			} else {
				me.lookupReference('holdFromGLBtn').setText('Release Hold');
				me.lookupReference('btnUnFinalize').enable();
				me.lookupReference('btnRegenerateReports').enable();
				if (isRemapFringeAuth) {
					me.lookupReference('btnRemapFringes').enable();
				}
				me.lookupReference('btnAujustTaxes').disable();
				me.lookupReference('btnAujustDeductions').disable();
				me.lookupReference('btnAdjustBilling').disable();
				me.lookupReference('btnInvoiceDisplayReports').disable();
				me.lookupReference('btnPrintChecks').enable();
				me.lookupReference('btnPrintReports').enable();
				me.lookupReference('btnExportReports').enable();
				me.lookupReference('btnNotes').disable();
				me.lookupReference('holdFromGLBtn').enable();
				me.lookupReference('btnAddDDEffectiveDate').disable();
				me.lookupReference('btnExportPayrollUploads').enable();
			}
		} else {
			me.enableDisablebuttons(null);
			me.lookupReference('btnExportPayrollUploads').disable();
		}
	},

	checkPreviledgeBeforeViewRender : function() {
		// Write code here to enable /hide any button based upon
		// priviledge
		var me = this;
		if (!Permission.isUserAuthorized("InvoiceUnFinalize", null)) {
			me.lookupReference('btnUnFinalize').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceAdjustTaxes", null)) {
			me.lookupReference('btnAujustTaxes').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceAdjustDeductions", null)) {
			me.lookupReference('btnAujustDeductions').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceAdjustBilling", null)) {
			me.lookupReference('btnAdjustBilling').hide();
		}
		if (!Permission.isUserAuthorized("InvoicePrintChecks", null)) {
			me.lookupReference('btnPrintChecks').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceHoldFromGL", null)) {
			me.lookupReference('holdFromGLBtn').hide();
		}
		if (!Permission.isUserAuthorized("InvoiceDDEffectiveDate", null)) {
			me.lookupReference('btnAddDDEffectiveDate').hide();
		}
		if (!Permission.isUserAuthorized("SaveAutoChksPrint", null)) {
			me.lookupReference('btnInvSaveAuto').hide();
			
		} if (Permission.isUserAuthorized("InvoiceApprove", null)) {
			me.lookupReference('approvebtn').show();
			me.lookupReference('approvebtn').disable();
		}else{
			me.lookupReference('approvebtn').hide();
		}
	},
	populateDefaultValuesAfterViewRender : function() {
		// Write code here to populate default values in view after view render
		var me = this;
		me.populateBankAccount();
		// populate office combo
		var invoiceOfficeStore = this.getViewModel().getStore('invoiceOfficeComboList');
		invoiceOfficeStore.load(function(records, operation, success) {
			if (success && records.length > 0) {
				// set Default value for office combo
				me.getStore('invoiceOfficeComboList').insert(0, {
					'officeId' : null,
					'processCenterName' : '* - ALL OFFICES'
				});
				me.lookupReference('cmbInvoiceOffice').setValue(Helper.getLoginData().officeId);
				me.fetchInvoiceList(0);
			}
			// disable the buttons
			me.enableDisablebuttons(null);
		});
		me.getStore('invoiceList');
		var printchecked = Ext.getCmp('btnPrintChecks').pressed;
		if(!printchecked) {
			me.checkRunningStatusInvoices();
		}
		me.lookupReference('btnExportPayrollUploads').disable();
	},
	populateCheckPrinter : function() {
		var me = this;
		var checkPrinterStore = me.getStore('checkPrinterList');
		checkPrinterStore.getProxy().setExtraParams({
			'officeId' : officeId,
			'printerType' : 'checkPrinter'
		});
		checkPrinterStore.load();
	},

	populateReportPrinter : function() {
		var me = this;
		var reportPrinterStore = me.getStore('reportPrinterList');
		reportPrinterStore.getProxy().setExtraParams({
			'officeId' : officeId,
			'printerType' : 'reportPrinter'
		});
		reportPrinterStore.load();
	},
	
	populateBankAccount : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var bankAccountStore = me.getStore('bankAccountList');
		bankAccountStore.getProxy().setExtraParams({
			'eorId' : eorId
		});
		bankAccountStore.load();
	},

	enableDisablebuttons : function(selected) {
		var me = this;
		var isRemapFringeAuth = Permission.isUserAuthorized("RemapFringes", null);
		if (selected != null) {
			me.lookupReference('btnUnFinalize').enable();
			me.lookupReference('btnRegenerateReports').enable();
			if (isRemapFringeAuth) {
				me.lookupReference('btnRemapFringes').enable();
			}
			me.lookupReference('btnAujustTaxes').enable();
			me.lookupReference('btnAujustDeductions').enable();
			me.lookupReference('btnAdjustBilling').enable();
			me.lookupReference('btnInvoiceDisplayReports').enable();
			me.lookupReference('btnPrintChecks').enable();
			me.lookupReference('btnPrintReports').enable();
			me.lookupReference('btnExportReports').enable();
			me.lookupReference('btnNotes').enable();
			me.lookupReference('holdFromGLBtn').enable();
			me.lookupReference('btnShowErrorWarnings').enable();
			me.lookupReference('btnUploadInvoice').enable();
			me.lookupReference('btnInvSaveAuto').enable();
		} else {
			me.lookupReference('btnUnFinalize').disable();
			me.lookupReference('btnRegenerateReports').disable();
			me.lookupReference('btnRemapFringes').disable();
			me.lookupReference('btnAujustTaxes').disable();
			me.lookupReference('btnAujustDeductions').disable();
			me.lookupReference('btnAdjustBilling').disable();
			me.lookupReference('btnInvoiceDisplayReports').disable();
			me.lookupReference('btnPrintChecks').disable();
			me.lookupReference('btnPrintReports').disable();
			me.lookupReference('btnExportReports').disable();
			me.lookupReference('btnNotes').disable();
			me.lookupReference('holdFromGLBtn').disable();
			me.lookupReference('btnShowErrorWarnings').disable();
			me.lookupReference('achDebitBtn').disable();
			me.lookupReference('achDebitApprovedBtn').disable();
			me.lookupReference('achDebitNoteBtn').disable();
			me.lookupReference('approvedUserId').hide();
			me.lookupReference('approvedDate').hide();
			me.lookupReference('btnAddDDEffectiveDate').disable();
			me.lookupReference('achDebitBtnUnclick').disable();
			me.lookupReference('btnUploadInvoice').disable();
			me.lookupReference('btnInvSaveAuto').disable();
			
			me.lookupReference('ddEffectiveDate').setValue(Ext.Date.add(new Date(), Ext.Date.DAY, 1));
			//me.lookupReference('btnExportPayrollUploads').disable();
			if(!Permission.getIsMasterAdmin()){
				me.lookupReference('achDebitBtnUnclick').hide();
			} else {
				me.lookupReference('achDebitBtnUnclick').disable();
			}
			me.lookupReference('uploadFileRef').disable();
		}
	},
	
	onInvoiceOfficeSelect : function(combo, record, eOpts) {
		// write code here on office selection
		var me = this;
		me.lookupReference('officeNameColumn').show();
	},	
	
	onInvoiceAllClientsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('cbInvoiceAllProjects').setValue(true);
			me.lookupReference('clientNameColumn').show();
			me.lookupReference('projectNameColumn').show();
		} else {
			me.lookupReference('clientNameColumn').hide();
		}
	},
	onInvoiceAllProjectsSelect : function(field, newValue, oldValue, eOpts) {
		var me = this;
		// write code here on all Projects check box select
		if (newValue) {
			me.lookupReference('projectNameColumn').show();
		} else {
			me.lookupReference('projectNameColumn').hide();
		}
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.enableDisablebuttons(null);
	},

	onACHDebitBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData();
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		
		var paramsObject = {
			invoiceGroupId : invoiceGroupId
		};
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to select ACH Debit?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.updateACHDebit('invoiceController/updateAchDebit', paramsObject);
					me.lookupReference('achDebitBtn').disable();
					me.lookupReference('achDebitNoteBtn').disable();
				} else {
					return;
				}
			}
		});
	},
	
	onACHDebitBtnUnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData();
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		var invoiceGroupData = selectedRecord;
		
		
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		
		if(Helper.checkTimeBefore430(invoiceGroupData.achDebitDate) == false 
				|| invoiceGroupData.invoiceGroupStatus == 'Sent to GL'
				|| invoiceGroupData.isInvoiceLockedForACHDebit == 1) {
			Ext.Msg.show({
				title : 'Error',
				msg : 'Unclick COD not allowed',
				icon : Ext.Msg.INFO,
				buttons : Ext.Msg.OK
			});
			return;
		}
		var paramsObject = {
			invoiceGroupId : invoiceGroupId
		};
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to Unclick ACH Debit?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.updateACHDebit('invoiceController/updateAchDebitUnclick', paramsObject);
					me.lookupReference('achDebitBtn').enable();
					me.lookupReference('achDebitNoteBtn').enable();
				} else {
					return;
				}
			}
		});
	},

	onACHDebitApprovedBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelection()[0].getData();
		var invoiceGroupId = selectedRecord.invoiceGroupId;
		var isFinalized = 1;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		if(selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("ERRORED")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("QUEUE")
				|| selectedRecord.invoiceGroupStatus.toUpperCase().startsWith("RUNNING")){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		var paramsObject = {
			invoiceGroupId : invoiceGroupId,
			updateUser : Helper.getLoginUserId(),
			eorId      : eorId,
			isFinalized  : isFinalized
		};
		
		me.updateACHDebit('gtnController/achDebitApprove', paramsObject);
		me.lookupReference('achDebitApprovedBtn').disable();
		me.lookupReference('achDebitNoteBtn').disable();
	},

	updateACHDebit : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					me.onRefreshBtnClick();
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
				}
			}
		});
	},

	onACHDebitNoteBtnClick : function(btn) {
		var me = this;
		var achDebitNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var achDebitNoteController = achDebitNoteWindow.getController();

		var parentKey = me.lookupReference('invoiceGroupListGrid').getSelection()[0].get('invoiceGroupId');
		var parentTable = 'ACHINVG';

		achDebitNoteController.lookupReference('txtParentKey').setValue(parentKey);
		achDebitNoteController.lookupReference('txtParentTable').setValue(parentTable);

		achDebitNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		achDebitNoteController.lookupReference('isShowOnInvoiceCb').hide();

		var noteStore = achDebitNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();

		// pass parent controller to pop up window
		achDebitNoteController.parentViewController = me;
	},
	
	onUnFinalizeBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var unfinalizeInvoiceList = [];
		for (var i = 0; i < selectedRecord.length; i++ ) {
			var unfinalizeList = {};
			unfinalizeList.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			unfinalizeList.userId = Helper.getLoginUserId();
			unfinalizeList.isExecutivePay = selectedRecord[i].get('isExecutivePay');
			unfinalizeList.batchType = selectedRecord[i].get('batchType');
			unfinalizeList.invoiceGroupStatus = selectedRecord[i].get('invoiceGroupStatus');
			if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "RUNNING" || selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "QUEUE") {
				Helper.showMessage('', "Invoice Group status is " +selectedRecord[i].get('invoiceGroupStatus')+ " and unable to unfinalize.", btn, Ext.Msg.ALERT);
				return;
			}
			unfinalizeInvoiceList.push(unfinalizeList);
		}
		var msg = null;
		if (selectedRecord.length == 1) {
			msg = 'Are you sure you want to unFinalize this Invoice Groups';
		} else {
			msg = 'Are you sure you want to unFinalize these Invoice Groups';
		}
		Ext.Msg.show({
			title : 'Confirm',
			msg : msg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					me.unFinalizeInvoice(unfinalizeInvoiceList);
					me.enableDisablebuttons(null);
				} else {
					return;
				}
			}
		});
	},
	unFinalizeInvoice : function(unfinalizeInvoiceList) {
		var me = this;
		// update the due date
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : 'invoiceController/unFinalizeInvoice?isAdmin=' + Permission.getIsMasterAdmin(),
			timeout : 6000000,
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : unfinalizeInvoiceList,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result < 0) {
						var msg = '';
						var title = 'Warning';
						if (result == -2) {
							msg = 'Cannot be Unfinalized, Some Invoices were already SENT TO GL';
						} else if (result == -3) {
							msg = 'Some Invoices are Locked, Cannot be Unfinalized.';
							title = 'Error';
						} else {
							msg = 'Cannot be Unfinalized, Some Invoices were already Unfinalized';
						}						
						Ext.Msg.show({
							title : title,
							msg : msg,
							buttons : Ext.Msg.OK,
							icon : null,
							fn : function(btn) {
								if (btn === 'ok') {
									me.onRefreshBtnClick();
								} else {
									return;
								}
							}
						});
					} else {
						me.onRefreshBtnClick();
						// preInvoice will Refresh
						var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
						if (preInvoiceView != undefined) {
							var preInvoiceController = preInvoiceView.getController();
							preInvoiceController.onRefreshBtnClick();
						}
						// timeCard will Refresh
						var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
						if (timecardView != undefined) {
							var timecardController = timecardView.getController();
							timecardController.getTimecardList();
							Ext.MessageBox.hide();
							timecardController.setButtonsDisabled();
						}
					}
				} catch (ex) {
					// Hide the progress bar upon
					// success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
					me.onRefreshBtnClick();
				}
			}
		});
	},

	onRemapFringesBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0];
		
		var selectionIndex = me.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectedRecord);
		var invoiceStore = me.getStore('invoiceList').getAt(selectionIndex);
		
		if(selectedRecord.get('invoiceGroupStatus').toUpperCase().indexOf("QUEUE") != -1){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.get('invoiceGroupStatus')+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}

		if (selectedRecord) {
			var paramsObject = {
				invoiceGroupId : selectedRecord.get('invoiceGroupId'),
				updateUser : Helper.getLoginUserId()
			};

			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to Remap Fringes',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						invoiceStore.set('invoiceGroupStatus', 'RUNNING');
						invoiceStore.commit();
						me.sendAjaxRequestForRemapFringes('invoiceController/remapFringes', paramsObject);
						me.enableDisablebuttons(null);
					} else {
						return;
					}
				}
			});
		}
	},

	sendAjaxRequestForRemapFringes : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var result = Ext.decode(response.responseText);
					if (result.procedureReturnCode < 0) {
						Ext.Msg.alert('Error', result.errorMessage);
					} else {
						me.onRefreshBtnClick();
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
				} 
			}
		});
	},

	onAdjustTaxesBtnClick : function(btn) {
		var me = this;
		// write Adjust tax code here
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var eorTaxesTab = Ext.ComponentQuery.query('main-eor-invoice-adjusttaxes-eortaxes', tabPanel)[0];
		if (eorTaxesTab != undefined) {
			tabPanel.remove(eorTaxesTab);
		}
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		
		
		if(selectedRecord.invoiceGroupStatus.toUpperCase().indexOf("QUEUE") != -1){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}

		Helper.showScreen("EOR Taxes", "EOR Taxes", '', 'main-eor-invoice-adjusttaxes-eortaxes', me, false, '');
		var eorTaxesView = Ext.ComponentQuery.query('main-eor-invoice-adjusttaxes-eortaxes')[0];
		var eorTaxesViewController = eorTaxesView.getController();
		eorTaxesViewController.lookupReference('eorTaxesInvoiceGroup').setValue(selectedRecord.invoiceGroupId);
		eorTaxesViewController.isAdjustmentBatch = selectedRecord.isAdjustment;
		eorTaxesViewController.resetNetTotal('0.00', '0.00', selectedRecord.isAdjustment);
		
		if(!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('AdjustTaxes_RW',null)){
			eorTaxesViewController.lookupReference('calculatedOnEditable').hide();
			eorTaxesViewController.lookupReference('calculatedOnEditable').disable();
			eorTaxesViewController.lookupReference('calculatedOnUneditable').show();	
		}else{
			eorTaxesViewController.lookupReference('calculatedOnUneditable').hide();
			eorTaxesViewController.lookupReference('calculatedOnUneditable').disable();
			eorTaxesViewController.lookupReference('calculatedOnEditable').show();	
		}

		var eorTaxesStore = eorTaxesViewController.getStore('eorTaxEmployeeComboList');
		eorTaxesStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		eorTaxesStore.load();
	},
	
	onAdjustDeductionsBtnClick : function(btn) {
		var me = this;
		// write Adjust Deductions code here
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
		var eorTaxesTab = Ext.ComponentQuery.query('main-eor-invoice-adjustdeductions', tabPanel)[0];
		if (eorTaxesTab != undefined) {
			tabPanel.remove(eorTaxesTab);
		}
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;

		
		if(selectedRecord.invoiceGroupStatus.toUpperCase().indexOf("QUEUE") != -1){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		Helper.showScreen("Adjust Deductions", "Adjust Deductions", '', 'main-eor-invoice-adjustdeductions', me, false, '');
		var adjustDeductionsView = Ext.ComponentQuery.query('main-eor-invoice-adjustdeductions')[0];
		var adjustDeductionsViewController = adjustDeductionsView.getController();
		adjustDeductionsViewController.lookupReference('postTaxDeductionsInvoiceGroup').setValue(selectedRecord.invoiceGroupId);
		adjustDeductionsViewController.isAdjustmentBatch = selectedRecord.isAdjustment;
		adjustDeductionsViewController.resetNetTotal('0.00', '0.00', selectedRecord.isAdjustment);

		var adjustDeductionsStore = adjustDeductionsViewController.getStore('postTaxDeductionEmployeeComboList');
		adjustDeductionsStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		adjustDeductionsStore.load();
	},

	onAdjustBillingBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		
		if(selectedRecord.invoiceGroupStatus.toUpperCase().indexOf("QUEUE") != -1){
			Helper.showMessage('Error', "Invoice Group status is " +selectedRecord.invoiceGroupStatus+ " and unable to update.", null, Ext.MessageBox.ERROR);
			return;
		}
		var adjustBillingExistView = Ext.ComponentQuery.query('main-eor-invoice-adjustBilling')[0];
		if (adjustBillingExistView != undefined) {
			adjustBillingExistView.destroy();
		}
		Helper.showScreen("AdjustBilling", "Billing Adjustment", '', 'main-eor-invoice-adjustBilling', me, false, '');
		var adjustBillingView = Ext.ComponentQuery.query('main-eor-invoice-adjustBilling')[0];
		var adjustBillingViewController = adjustBillingView.getController();
		adjustBillingViewController.lookupReference('eorBillingInvoiceGroup').setValue(selectedRecord.invoiceGroupId);
		adjustBillingViewController.clientId = selectedRecord.clientId;
		if(!Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('AdjustBilling_RW',null)){
			adjustBillingViewController.lookupReference('dspBilledOnField').show();
		}else{
			adjustBillingViewController.lookupReference('txtBilledOnField').show();		
		}
		var employeeListStore = adjustBillingViewController.getStore('employeeList');
		employeeListStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		employeeListStore.load();

		var adjustBillingTypeStore = adjustBillingViewController.getStore('billingTypeComboList');
		adjustBillingTypeStore.getProxy().setExtraParams({
			'invoiceGroupId' : selectedRecord.invoiceGroupId
		});
		adjustBillingTypeStore.load();
	},

	onPrintChecksBtnClick : function(btn) {
		// write Print checks code here
		var me = this;
		var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var currentForm = me.lookupReference('invoiceGroupForm').getValues();
		currentForm.userId = Helper.getLoginUserId();
		currentForm.officeId = officeId;
		delete currentForm.reportPrinterId;
		delete currentForm.printerId;

		var printer = me.lookupReference('invoiceGroupForm').getValues();
		printer.printerName = me.lookupReference('cmbCheckPrinter').getRawValue();
		delete printer.checkSortOrder;
		delete printer.payDate;
		delete printer.bankId;
		delete printer.reportPrinterId;

		currentForm.printer = printer;
		var printJobs = [];

		if (me.lookupReference('cmbCheckPrinter').getValue() == null) {
			Helper.showMessage('Alert', 'A Check Printer must be selected.', null, Ext.MessageBox.ALERT);
			me.lookupReference('cmbCheckPrinter').focus();
			return;
		}
		
		var reprintChecks = false;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var count = selectedRecord.length;

		for (var i = 0; i < selectedRecord.length; i++ ) {
			
			if (me.lookupReference('cmbBankName').getValue() == null && !selectedRecord[i].get('isAutoMode').startsWith('Y')) {
				Helper.showMessage('Alert', 'A Bank Account must be selected.', null, Ext.MessageBox.ALERT);
				me.lookupReference('cmbBankName').focus();
				return;
			}
			
			if (selectedRecord[i].get('isChecksPrinted') == '1') {
				if (!Permission.isUserAuthorized("InvoiceReprintChecks", null)) {
					Helper.showMessage('Alert', 'Checks have already been printed for Invoice Group ' + selectedRecord[i].get('invoiceGroupId') + ' and you are not authorized to re-print checks.', null, Ext.MessageBox.ALERT);
					return;
				} else {
					if (count > 1) {
						Helper.showMessage('Alert', 'To re-print checks, you must select only one invoice group.', null, Ext.MessageBox.ALERT);
						return;
					} else {
						reprintChecks = true;
					}
				}
			}

			var currentForm = me.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printer = {
				printerId : currentForm.printerId,
				printerName : me.lookupReference('cmbCheckPrinter').getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			printJobs.push(jobs);
			
			if(selectedRecord[i].get('isAutoMode').startsWith('Y') || selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('READY TO PRINT')){
				
				if(!(selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('READY TO PRINT') || selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('PROCESSED-CP(H)') || selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('SENT TO GL')) 
				        || !selectedRecord[i].get('isAutoMode').startsWith('Y')){
					Helper.showMessage('Alert',"Cannot perform check print for Invoice only Approval status and when auto mode is Y", null, Ext.MessageBox.ALERT);
					return;
				}
				
				var creditTerms= selectedRecord[i].get('creditTerms').toUpperCase();
				var approvalStatus = selectedRecord[i].get('approvalStatus');
	            if((creditTerms == 'COD CK' || creditTerms == 'COD ACH' || creditTerms == 'COD EFT' ) && approvalStatus != 'Invoice Only' && selectedRecord[i].get('isAchDebit') == 0){
	            	Helper.showMessage('Alert',selectedRecord[i].get('invoiceGroupId')+' - Invalid approval status for COD credit terms batches');
	            	return;
				}
				
			}else{
				if ((!selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('PROCESSED')) && (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'SENT TO GL')) {
					Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Print checks.', null, Ext.MessageBox.ALERT);
					return;
				}
			}
			
			

			
		}

		if (!reprintChecks) { // get sort order if first-time
			if ((me.lookupReference('cmbCheckSortOrder').getValue() == null) || (Ext.isEmpty(me.lookupReference('cmbCheckSortOrder').getValue()))) {
				Helper.showMessage('Alert', 'A Check sort order must be selected.', null, Ext.MessageBox.ALERT);
				me.lookupReference('cmbCheckSortOrder').focus();
				return;
			}
		}
		//check whether ACH Debit is confirmed for ACH invoice or not
		var countInvoiceGroupsInSet = 0;
		var invoiceGroups = '';
		for (var i = 0; i < selectedRecord.length; i++ ) {
			invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + selectedRecord[i].get('invoiceGroupId');
			countInvoiceGroupsInSet++;
		}
		var paramsObject = {
			invoiceGroupIds : invoiceGroups
		};
		
		if(selectedRecord[0].get('isAutoMode').startsWith('Y')){
			me.performPrintCheck(reprintChecks, printJobs, selectedRecord);
			
		}else{
			Ext.Ajax.request({
				url : 'invoiceController/checkACHDebitToConfirmOrNot',
				timeout : 6000000,
				method : 'POST',
				params : paramsObject,
				success : function(response) {
					try {
						var result = response.responseText;
						if (result == 'OKAY TO PRINT CHECKS' && result != null) {
							me.performPrintCheck(reprintChecks, printJobs, selectedRecord);
						} else {
							Helper.showMessage('Information', result, null, Ext.MessageBox.INFO);
							return false;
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
					}
				}
			});
		}
		
	},
	
	performPrintCheck : function(reprintChecks, printJobs, selectedRecord) {
		var me = this;
		
		if (reprintChecks) { // only one IG if reprinting checks
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Checks have already been printed for Invoice Group ' + selectedRecord[0].get('invoiceGroupId') + '.  Are you sure you want to re-print checks?.',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.showCheckNumWin(printJobs, selectedRecord, me.lookupReference('cmbCheckSortOrder').getValue());
					} else {
						return;
					}
				}

			});
		} else {
			var selectionRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
			var urlHolder;
			var validCheck = false;
			validCheck = me.checkPrintCheckStatus(printJobs);
			if (!validCheck) {
				me.onRefreshBtnClick();
				return;
			} else {
				// for update status to RUNNING
				for (var i = 0; i < selectionRecord.length; i++) {
					var selectionIndex = me.lookupReference('invoiceGroupListGrid').getStore().indexOf(selectionRecord[i]);
					var invoiceStore = me.getStore('invoiceList').getAt(selectionIndex);
					invoiceStore.set('invoiceGroupStatus', 'QUEUE');
					invoiceStore.set('payDate', me.lookupReference('invoiceGroupForm').getValues().payDate);
					invoiceStore.commit();
				}

				//if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == false){
				Helper.showMessage('Info', 'These Checks have been submitted for printing.', null, Ext.MessageBox.ALERT);
				//}
				me.enableDisablebuttons(null);
				urlHolder = selectedRecord[0].get('isAutoMode').startsWith('Y') ? 'gtnController/autoPrintChecks' : 'gtnController/printChecks';
				Ext.Ajax.request({
					url: urlHolder,
					timeout: 1500000,
					method: 'POST',
					headers: {
						"Accept": "application/json"
					},
					jsonData: printJobs,
					success: function (response) {
						try {
							var result = Ext.decode(response.responseText);
							var count = 0;
							var copies = 0;
							var msg = "";
							var lastCheck = null;
							var firstCheck = null;
							var totalNetAmount = null;
							var len1 = result.length - 1;
							var countInvoiceGroupsInSet = 0;
							var invoiceGroups = '';
							//me.updateInvoiceProcessStatus("checksprint");
							for (var i = 0; i < result.length; i++) {
								if (result[i].errorMessage == null) {
									if (Helper.getLoginData() && Helper.getLoginData().queueEnabled == true) {
										//msg += 'Check Print has been submitted for Invoice Group #' + result[i].invoiceGroupId + " it is in progress " + ".<br/>";
									} else {
										msg += 'Check Print has been submitted for ' + result[i].countOfChecks + ' Check(s): ' + result[i].firstCheckNumber + ' through ' + result[i].lastCheckNumber + ' for Invoice Group #' + result[i].invoiceGroupId + '.<br/>';
									}
									count += result[i].countOfChecks;
									copies += result[i].copies;
									totalNetAmount = result[i].totalNetAmount;
									firstCheck = result[0].firstCheckNumber;
									lastCheck = result[len1].lastCheckNumber;
								}
								invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + result[i].invoiceGroupId;
								countInvoiceGroupsInSet++;
							}
							me.updateInvoiceProcessStatus(invoiceGroups, 0);
							if (Helper.getLoginData() && Helper.getLoginData().queueEnabled == false) {
								msg += 'A total of ' + count + ' Checks have been printed for ' + copies + ' Invoice Groups, check numbers ' + firstCheck + ' through ' + lastCheck + ' for a total value of ' + totalNetAmount;//
							}
							if (result.length == 1) {
								if (result[0].errorMessage != null) {
									msg = 'Check Print will processed for Invoice Group #' + result[0].invoiceGroupId + '';
								}
							}
							if (Helper.getLoginData() && Helper.getLoginData().queueEnabled == false) {
								Ext.Msg.show({
									title: 'Printing',
									msg: msg,
									buttons: Ext.Msg.OK,
									fn: function (btn) {
										if (btn === 'ok') {
											// timeCard will Refresh
											if (Helper.getLoginData() && Helper.getLoginData().queueEnabled == false) {
												me.onRefreshBtnClick();
											}
											var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
											if (timecardView != undefined) {
												var timecardController = timecardView.getController();
												timecardController.getTimecardList();
												Ext.MessageBox.hide();
												timecardController.setButtonsDisabled();
											}
										} else {
											return;
										}
									}

								})
							}
						} catch (ex) {
							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
							me.onRefreshBtnClick();
							if (ex.Message) {
								Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
							}
						}

					},
					failure: function (response) {
						if (response.responseText) {
							//Ext.Msg.alert('Error', response.responseText);
							Ext.Msg.show({
								title: 'Error',
								msg: response.responseText,
								buttons: Ext.Msg.OK,
								fn: function (btn) {
									if (btn === 'ok') {
										// timeCard will Refresh
										me.onRefreshBtnClick();
										var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
										if (timecardView != undefined) {
											var timecardController = timecardView.getController();
											timecardController.getTimecardList();
											Ext.MessageBox.hide();
											timecardController.setButtonsDisabled();
										}
									} else {
										return;
									}
								}
							});
						}
					}
				});
			}
		}
	},

	checkPrintCheckStatus : function(printJobs) {
		var me = this;
		var validCheck = false;
		Ext.Ajax.request({
			url: 'gtnController/checkPrintCheckStatus',
			timeout: 1500000,
			method: 'POST',
			async : false,
			headers: {
				"Accept": "application/json"
			},
			jsonData: printJobs,
			success: function (response) {
				var result = Ext.decode(response.responseText);
				if (result != null && result.length > 0) {
					validCheck = false;
					alreadyPrintedChecksExists = result;
					var invoiceGroupIds = "";
					for (var i = 0; i < result.length; i++) {
						invoiceGroupIds = invoiceGroupIds + (i > 0 ? "," : "") + result[i];
					}
					Ext.Msg.show({
						title: 'Error',
						msg: 'Some other user has already modified the invoice group',
						buttons: Ext.Msg.OK,
						fn: function (btn) {
							if (btn === 'ok') {
								validCheck = false;
							}
						}
					});
				} else {
					validCheck = true;
				}
			},
			failure: function (response) {
				Ext.Msg.show({
					title: 'Error',
					msg: response.responseText,
					buttons: Ext.Msg.OK,
					fn: function (btn) {
						if (btn === 'ok') {
							validCheck = false;
						}
					}
				});
			}
		});
		return validCheck;
	},
	
	showCheckNumWin : function(printJobs, selectedRecord, cmbCheckSortOrder) {
		var me = this;
		var checkNumberWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.CheckNumberWindow');
		var checkNumberController = checkNumberWindow.getController();
		checkNumberController.printJobs = printJobs;
		checkNumberController.selectedRecord = selectedRecord;
		checkNumberController.cmbCheckSortOrder = cmbCheckSortOrder;
		checkNumberController.parentViewController = me;
	},

	onPrintReportsBtnClick : function(btn) {
		// write print report code here
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		
		
		
		var selectedId = '';
		var officeId = me.lookupReference('cmbInvoiceOffice').getValue();
		var printJobs = [];
		if (me.lookupReference('cmbReportPrinter').getValue() == null) {
			Helper.showMessage('Alert', 'A Report Printer must be selected.', null, Ext.MessageBox.ALERT);
			me.lookupReference('cmbReportPrinter').focus();
			return;
		}
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if ((selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('RUNNING'))
					|| (selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('QUEUE'))) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Print reports.', null, Ext.MessageBox.ALERT);
				return;
			}
			if (selectedRecord[i].get('isCheckNumbersAssigned') == '0') {
				if (selectedRecord[i].get('invoiceGroupId')) {
					if (selectedId.length > 0)
						selectedId += ',';
					selectedId += selectedRecord[i].get('invoiceGroupId');
				}
			}

			var currentForm = me.lookupReference('invoiceGroupForm').getValues();
			currentForm.userId = Helper.getLoginUserId();
			currentForm.officeId = officeId;
			var printCmb = me.lookupReference('cmbReportPrinter');
			var printer = {
				printerId : printCmb.getValue(),
				printerName : printCmb.getRawValue()
			};
			delete currentForm.reportPrinterId;
			delete currentForm.printerId;

			currentForm.printer = printer;

			var jobs = {};
			jobs = currentForm;
			jobs.eorId = Helper.getEorId();
			jobs.clientId = selectedRecord[i].get('clientId');
			jobs.projectId = selectedRecord[i].get('projectId');
			jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
			jobs.batchType = selectedRecord[i].get('batchType');
			jobs.batchList = selectedRecord[i].get('batchList');
			jobs.invoiceList = selectedRecord[i].get('invoiceList');
			if(selectedRecord[i].get('invoiceRptName') != null){
				jobs.invoiceRptName = selectedRecord[i].get('invoiceRptName');
			}else{
				jobs.invoiceRptName = "Invoice Report";
			}
			printJobs.push(jobs);
		}

		if (selectedId.length > 0) {
			var msg = "Check Numbers for Invoice Groups " + selectedId + " have not been created. Press 'Yes' to continue printing or 'No' to stop.";
			Ext.Msg.show({
				title : 'Warn',
				msg : msg,
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						me.printReportWindow(printJobs);
					} else {
						return;
					}
				}
			});
		} else {
			me.printReportWindow(printJobs);
		}
	},
	printReportWindow : function(printJobs) {
		var me = this;
		var printReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.printreport.PrintReportWindow');
		var printReportController = printReportWindow.getController();
		printReportController.printJobs = printJobs;
		printReportController.parentViewController = me;
	},
	
	onExportReportsBtnClick : function(btn) {
		// write export report code here
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if ((selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('RUNNING'))
					|| (selectedRecord[i].get('invoiceGroupStatus').toUpperCase().startsWith('QUEUE'))) {
				Helper.showMessage('Alert', 'Invoice Group status is ' + selectedRecord[i].get('invoiceGroupStatus') + ' and unable to Export reports.', null, Ext.MessageBox.ALERT);
				return;
			}
		}
		var exportReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.exportreport.ExportReportWindow');
		var exportReportController = exportReportWindow.getController();
		exportReportController.parentViewController = me;
		exportReportController.requestFrom = btn.reference;
		exportReportWindow.show();
	},
	
	onHoldfromGLBtnClick : function(btn) {
		// write hold from gl code here
		var me = this;
		var isOnHold = 0;
		var updatedBy=null;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var countInvoiceGroupsInSet = 0;
		var invoiceGroups = '';
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != "PROCESSED-CP(H)") {
				Helper.showMessage('Error', "Contains Invoices with status other than Processed-CP(H) and unable to process.", btn, Ext.MessageBox.ERROR);
				return;
			}
			if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP(H)' || selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == 'PROCESSED-CP') {
				invoiceGroups = invoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + selectedRecord[i].get('invoiceGroupId');
				countInvoiceGroupsInSet++;
			}
		}
		if (invoiceGroups.length > 0) {
			if (me.lookupReference('holdFromGLBtn').getText() == 'Release Hold') {
				isOnHold = 0;
			} else {
				isOnHold = 1;
			}
			var paramsObject = {
				isOnHold : isOnHold,
				invoiceGroupIds : invoiceGroups,
				updatedBy:Helper.getLoginUserId()
			};
			// update the due date
			me.sendAjaxRequest(me, 'invoiceController/updateInvoiceGroupOnHold', paramsObject, me.lookupReference('invoiceGroupForm'), me.lookupReference('invoiceGroupListGrid'), true, '', true);
			me.enableDisablebuttons(null);
		}
	},
	sendAjaxRequest : function(viewController, serviceUrl, paramsObject, currentForm, currentGrid, isReloadGrid, message, isHoldBtnClick) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					if (isReloadGrid) {
						viewController.onRefreshBtnClick();
					}
					if (message != '' && message != null) {
						Helper.showMessage('Information', message, null, Ext.MessageBox.INFO);
					}
					/*if (isHoldBtnClick) {
						if (viewController.lookupReference('holdFromGLBtn').getText() == "Hold from GL")
							viewController.lookupReference('holdFromGLBtn').setText('Release Hold');
						if (viewController.lookupReference('holdFromGLBtn').getText() == "Release Hold")
							viewController.lookupReference('holdFromGLBtn').setText('Hold from GL');
					}*/
					
					var batchView = Ext.ComponentQuery.query('project-batches')[0];
                    if (batchView != undefined) {
                        var batchController = batchView.getController();
                        batchController.onRefreshBtnClick();
                    }
                  //Refreshing worklist data
            		var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
            		if (workListView != undefined) {
            			var workListController = workListView.getController();
            			if (workListController.getStore('workListDetails').getCount() > 0) {
							workListController.onRefreshBtnClick();
						}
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
				}
			}
		});
	},
	onNotesBtnClick : function(btn) {
		var me = this;
		var invoicingNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var invoicingNoteController = invoicingNoteWindow.getController();

		var parentKey = me.lookupReference('invoiceGroupListGrid').getSelection()[0].get('invoiceGroupId');
		var parentTable = 'INVG';

		invoicingNoteController.lookupReference('txtParentKey').setValue(parentKey);
		invoicingNoteController.lookupReference('txtParentTable').setValue(parentTable);

		invoicingNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		invoicingNoteController.lookupReference('isShowOnInvoiceCb').hide();

		var noteStore = invoicingNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();
		// pass parent controller to pop up window
		invoicingNoteController.parentViewController = me;
	},

	onRegenerateReportBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		for (var i = 0; i < selectedRecord.length; i++ ) {
			if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "RUNNING" || selectedRecord[i].get('invoiceGroupStatus').toUpperCase() == "QUEUE") {
				Helper.showMessage('', "Invoice Group status is "+ selectedRecord[i].get('invoiceGroupStatus') +" and unable to generate reports.", btn, Ext.Msg.ALERT);
				return;
			}
		}
		var regenerateReportWindow = Ext.create('CapsPay.view.mainview.eor.invoicing.RegenerateReportWindow');
		var regenerateReportController = regenerateReportWindow.getController();
		regenerateReportController.lookupReference('reportGroupCmb').setValue(selectedRecord[0].get('reportGroupId'));
		regenerateReportController.parentViewController = me;
	},
	
	processInvoiceGrp : function(btn) {
		var selectedInvoiceGrp = this.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		if (selectedInvoiceGrp.length > 0) {
			Helper.showMessage('', "Invoice Group" + selectedInvoiceGrp[0].data.idInvoiceGroup + " has been submitted for processing. When the status has updated to " + "'Processed' the report can be viewed from Display Report.", btn, Ext.Msg.INFO);
		}
	},
	onDisplayReportBtnClick : function(btn) {
		// write code here to display report
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var reportNameValue = "";
		if(selectedRecord.invoiceRptName != null){
			reportNameValue = selectedRecord.invoiceRptName;
		}else{
			reportNameValue = "Invoice Report";
		}
		if (selectedRecord.invoiceGroupStatus.toUpperCase() == "RUNNING" || selectedRecord.invoiceGroupStatus.toUpperCase() == "QUEUE") {
			Helper.showMessage('', "Invoice Group status is "+ selectedRecord.invoiceGroupStatus +" and unable to generate reports.", btn, Ext.Msg.ALERT);
			return;
		}
		var paramsObject = {
			invoiceGroupId : selectedRecord.invoiceGroupId,
			invoiceNumber :  selectedRecord.invoiceList,
			batchNumber : selectedRecord.batchList.replaceAll("*",""),
			isFinalized : 1,
			reportName : reportNameValue
		};

		me.sendAjaxRequestForReportAuditId('gtnController/getReportAuditIdByFuzzyName', paramsObject);
	},
	sendAjaxRequestForReportAuditId : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.setTimeout(6000000);
		//this.showProgressWindow('Report is in Progress, please wait...', 'Loading...');
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000, // 120 seconds
			method : 'GET',
			params : paramsObject,
			success : function(response) {
				try {
					var json = Ext.util.JSON.decode(response.responseText)
					var fmsresult = json.url;
					var reportStrName = json.REPORT_NAME;
					if(fmsresult){
						me.sendAjaxRequestforDisplayReportInvoice(fmsresult);
					}
					
					if (reportStrName) {
						if(json.REPORT_LENGTH_EXCEEDED != null && json.REPORT_LENGTH_EXCEEDED == 'TRUE') {
							Ext.Msg.alert('Status', 'File name has exceeded the maximum character limit');
						}
						var param = {
							userId : Helper.getLoginUserId(),
							reportName : json.REPORT_NAME
						};
						me.sendAjaxRequestforDisplayReport('gtnController/displayReport', param);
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
				}
			}
		});
	},
	PostToTarget : function(data, target, url) {
		// / <summary>Posts the data to the url and the response in displayed in the Iframe with id or specified target.</summary>
		// / <param name="data" type="JSON Object">The data to post to the server. Should be in key value pairs</param>
		// / <param name="target" type="String">Can be any of the following: _parent, _top, _child, _self, _blank or the frameID</param>
		// Reuse the Form also
		try {
			var pForm = $('#formPost');
			pForm.remove();
			pForm = $('<Form />').attr('id', 'formPost');
			$('body').append(pForm);

			pForm.attr('action', url).attr('method', 'GET').attr('target', target);
			if (data.batches)
				pForm.batches = JSON.stringify(data.batches);
			for ( var key in data ) {
				var hdnVar = $('<input />').attr('name', key).attr('value', data[key]).attr('type', 'hidden');
				pForm.append(hdnVar);
			}

			setTimeout(function() {
				pForm[0].submit();
			}, 100);
		} catch (err) {
			//(err);
		}
	},

	sendAjaxRequestforDisplayReport : function(serviceUrl, paramsObject) {
		var me = this;
		//Ext.MessageBox.hide();
		window.open(serviceUrl + "?auditReportId=" + paramsObject.auditReportId + "&userId=" + paramsObject.userId + "&reportName="+paramsObject.reportName, "_blank");
		return;
		var win = Ext.create('Ext.window.Window', {
			title : 'Reports',
			items : [{
				xtype : 'panel',
				layout : 'fit',
				id : 'reportPanel',
				height : '100%',
				width : '100%',
				html : '<iframe id="pdfiframe" name="pdfiframe" height="100%" width="100%" frameborder="0"/></iframe>'
			}]
		});
		win.show();
		me.PostToTarget(paramsObject, "pdfiframe", serviceUrl);
		return;
	},
	
	sendAjaxRequestforDisplayReportInvoice : function(serviceUrl) {
		var me = this;
		window.open(serviceUrl);
		return;
		
	},	

	onInvoiceSearchBtnClick : function(btn) {
		// Add search button click code
		this.fetchInvoiceList(0);
	},

	onShowErrorWarningsBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection()[0].data;
		var errorStore = Helper.getStoreObject('preInvoiceAuditController/getMessagesOrWarnings', 'CapsPay.model.eor.GtnMessage', {
			invoiceGroupId : selectedRecord.invoiceGroupId
		}, false);
		errorStore.load(function(records, operation, success) {
			if (success) {
				var errorGrid = Ext.create('CapsPay.view.mainview.eor.errorwin.ErrorWin');
				var data = Ext.decode(operation._response.responseText);
				errorGrid.down('grid').getStore().loadData(data);
			}
		});
	},
	
	renderInvoiceGroupStatus : function(value, metaData, record, rowIndex, colIndex, store, view) {
		// renderer for batch status
		var notes = "";
		var status = value;
		if (value != null && value != undefined && (value == 'Open')) {
			var note = record.get('notes');
			if (note != null && note != undefined && note.length > 0) {
				notes = " *";
			}
		}
		return (status + notes);
	},
	onEnterClick : function(button, e, options) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.fetchInvoiceList(0);
		}
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('batch').reset();
		me.lookupReference('batchType').clearValue();
		me.lookupReference('invoiceNumber').reset();
		me.lookupReference('statusCombo').clearValue();
		me.lookupReference('invoiceGroup').reset();
		me.lookupReference('fromPayDate').reset();
		me.lookupReference('toPayDate').reset();
		me.fetchInvoiceList(0);
	},

	fetchInvoiceList : function(isFinalize) {
		var me = this;
		if(isFinalize != undefined && me.isFinalize == 0){
			 me.isFinalize = isFinalize;
		}
		if(isFinalize == undefined && me.isFinalize == 1){
			isFinalize = me.isFinalize;
		}
		me.enableDisablebuttons(null);
		me.lookupReference('btnExportPayrollUploads').disable();
		var currentForm = me.lookupReference('panelInvoiceSearch').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var invoiceListStore = me.getStore('invoiceList');
		var endDate = new Date();
		var startDate = new Date();
		startDate.setMonth(endDate.getMonth() - 1);
		if (me.setDefaultPayDateSearch()) {
			currentForm.toPayDate = Ext.util.Format.date(endDate, Helper.getDefaultDateFormat());
			//past 6 months from current date
			/*var d = new Date();
			d.setMonth(d.getMonth() - 1);*/
			currentForm.fromPayDate = Ext.util.Format.date(startDate, Helper.getDefaultDateFormat());
			var textTitle = me.lookupReference('titleInfo');
			me.lookupReference('titleInfo').setText(textTitle.text + "<span> (Search results data from last 1 month to current date only)</span>");
		} else {
			var textTitle = me.lookupReference('titleInfo');
			me.lookupReference('titleInfo').setText(textTitle.text);
		}
		if(invoiceListStore != null && invoiceListStore != undefined){
			if (eorId > 0) {
				if(isFinalize != null && isFinalize != undefined  && isFinalize == 1){
					invoiceListStore.getProxy().setExtraParams({
						'eorId' : eorId,
						'invoiceGroupId' : null,
						'invoiceNumber' : null,
						'batchId' :  null,
						'officeId' : null,
						'clientId' : null,
						'projectId' : null,
						'batchType' : null,
						'status' : null,
						'showActive' : 1,
						'showAutoMode' : 0,
						'loginUserId' : Helper.getLoginUserId(),
						'searchStartDate' : Ext.util.Format.date(startDate, Helper.getDefaultDateFormat()),
						'searchEndDate' : Ext.util.Format.date(endDate, Helper.getDefaultDateFormat())
					});
				}else{
				invoiceListStore.getProxy().setExtraParams({
					'eorId' : eorId,
					'invoiceGroupId' : currentForm.invoiceGroupId > 0 ? currentForm.invoiceGroupId : null,
					'invoiceNumber' : currentForm.invoiceNumber,
					'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
					'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,// need to add static data - all offices
					'clientId' : currentForm.isFromAllClients ? null : clienHeaderId,
					'projectId' : currentForm.isFromAllProjects ? null : projectHeaderId,
					'batchType' : currentForm.batchType ? currentForm.batchType : null,
					'status' : currentForm.status ? currentForm.status : null,
					'showActive' : currentForm.showActive,
					'showAutoMode' : currentForm.showAutoMode ? 1 : 0,
					'loginUserId' : currentForm.isFromAllUsers == null || currentForm.isFromAllUsers == 0 ? Helper.getLoginUserId() : null,
					'searchStartDate' : currentForm.fromPayDate,
					'searchEndDate' : currentForm.toPayDate
					});
				}
				invoiceListStore.loadPage(1);
			} else {
				invoiceListStore.removeAll();
			}
		}
	},
	
	setDefaultPayDateSearch : function() {
		var me = this;
		var clientHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		if ((me.lookupReference('cbInvoiceAllClients').getValue() || clientHeaderId != null) && me.lookupReference('cbInvoiceAllProjects').getValue()
				&& me.lookupReference('invoiceAllUsers').getValue()
				&& me.lookupReference('batch').getValue() == null && me.lookupReference('batchType').getValue() == null
				&& me.lookupReference('invoiceNumber').getValue() == null && me.lookupReference('statusCombo').getValue() == null
				&& me.lookupReference('invoiceGroup').getValue() == null && me.lookupReference('fromPayDate').getValue() == null && me.lookupReference('toPayDate').getValue() == null) {
			return true;
		}
		return false;
	},
	
	onAddDDEffectiveDateBtnClick : function() {
        var me = this;
        var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
        var ddEffectiveDate = me.lookupReference('ddEffectiveDate').getValue();
        if(ddEffectiveDate == null || ddEffectiveDate == "" ){
            Ext.Msg.alert('Error', "Invalid date");
            return;
        }
        var invoiceGroups = "";
        for (var i = 0; i < selectedRecord.length; i++ ) {
            if (invoiceGroups.length > 1){
                invoiceGroups += ',';
                }
            invoiceGroups += selectedRecord[i].get('invoiceGroupId');
        }
        Helper.showProgressWin('Saving...', 'Please wait...');
        Ext.Ajax.setTimeout(6000000);
        Ext.Ajax.request({
            url : 'invoiceController/addDDEffectiveDate',
            headers : {
                "Accept" : "application/json"
            },
            method : 'POST',
            jsonData: true,
            params: {
                'ddEffectiveDate' : ddEffectiveDate,
                'invoiceGroups' : invoiceGroups,
                'userId' : Helper.getLoginUserId()
            },
            success : function(response) {
                //Ext.Msg.alert('Message', response.responseText);
                me.onRefreshBtnClick();
                me.lookupReference('btnAddDDEffectiveDate').disable();
                Ext.MessageBox.hide();
                view.destroy();
            },
            failure : function(response) {
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });
    },
    
    onUploadBtnClick : function(btn) {
    	var me = this;
    	var fileinput = Ext.ComponentQuery.query('#uploadInvoiceFile')[0];
        // Programmatically click the file input field
        fileinput.el.query('input[type=file]')[0].click();
    },
    
    uploadFile : function(filefield, e) {
    	var file = filefield.fileInputEl.dom.files[0];
    	var invoiceGroupId = this.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupId;
    	Ext.Msg.alert('Info', 'File upload to FMS initiated and scheduled to upload in sometime');

    	filefield.up('form').submit({
          url: 'invoiceController/uploadInvoiceFile',
   		  params : {'invoiceGroupId' : invoiceGroupId,
					'createdBy': Helper.getLoginUserId()},
   		success : function(form, action) {
   			Ext.MessageBox.hide();
   			/*Ext.Msg.alert('Message', 'File uploaded successfully');*/
            Ext.Msg.alert('Info', 'File uploaded successfully and scanning is in progress.');
   		  },
   		  failure : function(form, action) {
   			Ext.MessageBox.hide();
   			Ext.Msg.alert('', action.response.responseText);
   		  }		
        });
    },
    
    checkRunningStatusInvoices : function(){
    	var me = this;
    	var InvoiceGroups = '';
    	var processId = 0;
    	var countInvoiceGroupsInSet = 0;
    	try {
			var invoiceListStore = me.getStore('invoiceList');
			if (invoiceListStore!='undefined' && invoiceListStore != null){
				if (invoiceListStore!='undefined' && invoiceListStore.data.length > 0){
					for (index = 0; index < invoiceListStore.data.length; index++){
						var selectRecord = invoiceListStore.getAt(index);
						var InvoiceGroupId = selectRecord.get('invoiceGroupId');
						var status = selectRecord.get('invoiceGroupStatus').toUpperCase();
						var isAutoMode = selectRecord.get('isAutoMode');
						var approvalStatus = selectRecord.get('approvalStatus');
						var checkPrintDate = selectRecord.get('checkPrintDate');
						var today = new Date();
						var currentDay = today.getFullYear() + '-' + ((today.getMonth() + 1) < 10 ? '0' + (today.getMonth() + 1) : (today.getMonth() + 1)) + '-' + (today.getDate() < 10 ? '0' + today.getDate() : today.getDate());				
						
						if (status == 'RUNNING' || status == 'QUEUE' || (status == 'PROCESSED' && isAutoMode=='Y' && currentDay == checkPrintDate)) {
							InvoiceGroups = InvoiceGroups + (countInvoiceGroupsInSet > 0 ? "," : "") + InvoiceGroupId;
							processId = 2;
							countInvoiceGroupsInSet++;
						}
					}
					if (processId == 2){
					me.updateInvoiceProcessStatus(InvoiceGroups, processId);
					}			
				}
    		}
    	} catch (e) {
				console.clear();
				////("Error occurred while running inv trigger "+invoiceGrpId);
				//(e.message);
    		}
		if(Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
			setTimeout(function() {
				me.checkRunningStatusInvoices();
			}, 10000);
		}
    },
    
    updateInvoiceProcessStatus : function(invoiceGroups,processId){
		var me = this;
		try {
			if(invoiceGroups && (processId != 2 && invoiceGroups.length > 0) || processId == 2){
				var data =Helper.getInvoicesStatus(invoiceGroups);
				var store = Ext.getStore('invoiceListStoreId');
				var invoiceView = me.getView() == null ? Ext.ComponentQuery.query('main-eor-invoice')[0] : me.getView();
				var processedInvoices = "";
				var msg = "";
				var count = 0;
				var copies = 0;
				var msg = "";
				var msg1 = "";
				var lastCheck = null;
				var firstCheck = null;
				var totalNetAmount = null;
				var statusInvoice = "";
				var counter = 0;
				var countProcessedInvoiceGroups = 0;
				var invoiceGroupsArray = [];
				for(var j=0; j < data.length; j++) {
					var invoiceStatus = data[j].status;
					var invoiceGrpId = data[j].invoiceGroupId;
					var ddEffectiveDate = data[j].ddEffectiveDate;
					var processState = data[j].processState;
					var bankNumber = data[j].bankNo;
					var fromCheckNumber = data[j].fromCheckNum;
					var toCheckNumber = data[j].toCheckNum;
					var invoiceRptName = data[j].invoiceRptName;
					var clientCoordinatorName = data[j].clientCoordinatorName;
					var checkPrintDate = data[j].checkPrintDate;
					var index = store.findExact('invoiceGroupId', invoiceGrpId);
					if(index >= 0) {
						var selectRecord = store.getAt(index);
						selectRecord.set('invoiceGroupStatus', invoiceStatus);
						selectRecord.set('bankNumber', bankNumber);
						selectRecord.set('fromCheckNumber', fromCheckNumber);
						selectRecord.set('toCheckNumber', toCheckNumber);
						selectRecord.set('invoiceRptName', invoiceRptName);
						selectRecord.set('clientCoordinatorName', clientCoordinatorName);
						selectRecord.set('checkPrintDate', checkPrintDate);
						if(ddEffectiveDate && invoiceStatus.toUpperCase() == "PROCESSED-CP(H)"){
							store.getAt(index).set('ddEffectiveDate', ddEffectiveDate);
							var invoice = Ext.create('CapsPay.model.eor.Invoice');
							
							var invStore = me.fetchInvoiceTotalData(invoiceGrpId);
							if(invStore.data && invStore.data.length > 0) {
								Ext.apply(invoice.data, invStore.data[0]);
								index = store.findExact('invoiceGroupId', invoiceGrpId);
								store.removeAt(index);
								var dueDate = Ext.util.Format.date(new Date(invoice.data.dueDate), Helper.getDefaultDateFormat());
		                        invoice.data.dueDate=dueDate;
								store.insert(index, invoice);
								if(processState != null && processState == 2 ) {
									if(!(processedInvoices.indexOf(invoiceGrpId) !=-1)){
										processedInvoices = processedInvoices + (countProcessedInvoiceGroups > 0 ? "," : "") + invoiceGrpId;
										countProcessedInvoiceGroups++;
										if(invoiceGroups.indexOf(",") != -1){
	                                        invoiceGroupsArray = invoiceGroups.split(",");
	                                        invoiceGroups = invoiceGroupsArray.filter(function(invoiceGrpId) {
	                                        	  return processedInvoices.indexOf(invoiceGrpId.toString()) == -1;
	                                        	});
	                                        }
										msg += 'Check Print has been submitted for ' + invoice.data.checksCount + ' Check(s): ' + invoice.data.fromCheckNumber + ' through ' + invoice.data.toCheckNumber + ' for Invoice Group #' + invoiceGrpId + '.<br/>';
										count += invoice.data.checksCount;
										copies = copies+1;
										totalNetAmount += invoice.data.netAmount;
										if(firstCheck == null){
											firstCheck = invoice.data.fromCheckNumber;
										}
										lastCheck = invoice.data.toCheckNumber;
										if(msg != "" && msg.length > 0 && j==data.length-1){
											if(statusInvoice == "") {
												msg = msg += 'A total of ' + count + ' Checks have been printed for ' + copies + ' Invoice Groups, check numbers ' + firstCheck + ' through ' + lastCheck + ' for a total value of ' + totalNetAmount;
											}
											Ext.Msg.show({
												title : 'Printing',
												msg : msg,
												buttons : Ext.Msg.OK
											});
										}
									}
								}
							}
							
						}
						index = store.findExact('invoiceGroupId', invoiceGrpId);
						store.getAt(index).commit();
											
						if(invoiceStatus.toUpperCase().indexOf('PROCESSED') !== -1 || 
						   invoiceStatus.toUpperCase().indexOf('ERRORED') !== -1) {
							if(ddEffectiveDate && invoiceStatus.toUpperCase().indexOf('ERRORED') !== -1 && 
									processState != null && processState == 2){
								msg = 'Check Print will processed for Invoice Group #' + invoiceGrpId + '';
								statusInvoice="ERRORED";
							}
							if(invoiceView != null){
								me.enableDisbleAfterTriggerFinish(invoiceView);
							}
							if(selectRecord.getData() && selectRecord.getData() != null && selectRecord.getData().batchList){
								me.invokeTimecardTrigger(selectRecord.getData().batchList, invoiceGrpId);
							}
						}
					}
					if(invoiceStatus.toUpperCase() == "ERRORED"){
						 me.onRefreshBtnClick();
                         var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
                         if (timecardView != undefined) {
                             var timecardController = timecardView.getController();
                             timecardController.getTimecardList();
                             Ext.MessageBox.hide();
                             timecardController.setButtonsDisabled();
                         }
                         var preInvoiceView = Ext.ComponentQuery.query('main-eor-preinvoiceaudit')[0];
                         if (preInvoiceView != undefined) {
                 			var preInvoiceController = preInvoiceView.getController();
                 			preInvoiceController.onRefreshBtnClick();
                 		}
					}
					if(!(invoiceStatus.toUpperCase() == "PROCESSED" || invoiceStatus.toUpperCase() == "ERRORED" || invoiceStatus.toUpperCase() == "PROCESSED-CP(H)")){
						counter = counter+1;
					}
				}
				
				
				if(counter == 0){
					invoiceGroups = null;
				}
			}
			
		} catch (e) {
				//if(me.getView() != null){
				//Ext.destroy(me.getView());
			//}
			console.clear();
			//("Error occurred while running inv trigger "+invoiceGrpId);
			//(e.message);
		}
		if(invoiceGroups && Helper.getLoginData() && Helper.getLoginData().queueEnabled == true){
			setTimeout(function() {
				if ( processId != 2 ){
				me.updateInvoiceProcessStatus(invoiceGroups,1);
				}
			}, 10000);
		}
    },
    checkInvoicesProcessed : function(){
    	var me=this;
    	me.updateInvoiceProcessStatus('trigger');
    	setTimeout(function() {
			me.checkInvoicesProcessed();
		}, 10000);
    },

	invokeTimecardTrigger : function(batchId, invoiceGroupId){
		var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
		if (timecardView != undefined) {
			var batchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
			if(batchId && batchId.includes(",")) {
				var batchArray = batchId.split(",");
				for(var i=0; i < batchArray.length;i++ ){
					batchId = batchArray[i];
					if(batchId && batchCombo &&  batchId == batchCombo.getValue()){
						var timecardController = timecardView.getController();
						timecardController.getTimecardList();
						if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined && Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype == 'batch-timecard') {
							Ext.MessageBox.hide();
						}
						timecardController.setButtonsDisabled();
					}
				}

			} else {
				if(batchId && batchCombo &&  batchId == batchCombo.getValue()){
					var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
					var timecardController = timecardView.getController();
					if(timecardController) {
						timecardController.getTimecardList();
						if (Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab() != undefined && Ext.ComponentQuery.query('#centerTabPanelItemId')[0].getActiveTab().xtype == 'batch-timecard') {
							Ext.MessageBox.hide();
						}
						timecardController.setButtonsDisabled();
					}
				}
			}
		}
	},
	
	fetchInvoiceTotalData : function(invoiceGroupId){
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var showAutoMode = me.lookupReference('cbAutoMode').getValue();
		var paramsObject = {
				eorId : eorId,
				invoiceGroupId : invoiceGroupId,
				invoiceNumber : null,
				batchId : null,
				officeId : null,
				clientId : null,
				projectId : null,
				batchType : null,
				showActive : 1,
				showAutoMode : showAutoMode? 1 : 0,
				loginUserId : null,
				searchStartDate : null,
				searchEndDate : null,
				page: 1,
				startIndex: 0,
				pageSize: 200
		};
		var statusResponse = null;
		Ext.Ajax.request({
			url : 'invoiceController/getInvoiceList',
			timeout : 6000000, // 120 seconds
			method : 'GET',
			async : false,
			params : paramsObject,
			success : function(response) {
				try {
					statusResponse = Ext.util.JSON.decode(response.responseText)
					return statusResponse;
				} catch (ex) {
					//("Errro in helper : " + ex.Message);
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
				}
			}
		});
		return statusResponse;
	},
	
	onUploadInvoiceBtnClick : function(btn) {
		var me = this;
		var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
		var invoiceGroupId = this.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupId;
		var invoiceGroupStatus = '';
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var invoiceGroupIds="";
		var invoiceGroupList = [];
		var message=[];
		var type = btn.reference;
		var showActive = 1;
		
		if(type == 'btnUploadInvoice'){
			type = 'INVOICE';
		}
		
    	if(selectedRecord.length <= 10){
    		
			Ext.Msg.alert('Info', 'File upload to Studio+ initiated and scheduled to upload in sometime');
			
			for(var i=0; i<selectedRecord.length; i++){
				invoiceGroupStatus = selectedRecord[i].get('invoiceGroupStatus');
				if(invoiceGroupStatus == 'Sent to GL'){
					showActive = 0;
				}
				/*if(!(invoiceGroupStatus == 'ERRORED' || invoiceGroupStatus == 'Sent to GL' || invoiceGroupStatus == 'RUNNING' || invoiceGroupStatus == 'QUEUE')){
					invoiceGroupList.push(selectedRecord[i].get('invoiceGroupId'));
				}else{
					message.push(selectedRecord[i].get('invoiceGroupId')+' - Selected record has invalid status for file upload');
				}*/
				if(invoiceGroupStatus.toUpperCase() == 'PROCESSED' || invoiceGroupStatus.toUpperCase() == 'SENT TO GL'){
					var uploadDto = "";
					uploadDto = selectedRecord[i].get('invoiceGroupId');
					var reportName;
					var batches = selectedRecord[i].get('batchList');
					if(batches.search(/,/)>1){
						batches=batches.replace(/,/gi, "-");
					}
					uploadDto=uploadDto+"~"+batches+"~"+reportName;
					invoiceGroupList.push(uploadDto);
				}else{
					message.push(selectedRecord[i].get('invoiceGroupId')+" - Cannot process this record. File upload can only be performed on 'Processed' & 'Sent to GL' records.");
				}
			}
			
			if(message.length > 0){
	         	var conslodatedMsg='';
	         	var index;
	         	for (var i = 0; i < message.length; i++ ) {
	         		conslodatedMsg += message[i]+'</br>';         		
	         	}
	         	Ext.Msg.alert('Error',  conslodatedMsg);
				return;
	         }
			var paramsObject = {
				invoiceGroupList : invoiceGroupList,
				eorId          : eorId,
				type		   : type,
				showActive     : showActive
			};
			me.uploadInvoice('gtnController/uploadFile', paramsObject);
		}else{
			Ext.Msg.alert('Error Uploading File', 'Cannot process more than 10 Invoices at a time');
			return;
		}
    	
	},
	onIsAutoModeSelect : function(){
		var me = this;
		var isAutoMode = me.lookupReference('isAutoMode').getValue();
		if (isAutoMode == 1){
			//me.lookupReference('btnSaveAuto').enable();
			me.lookupReference('checkPrintDate').enable();
			me.lookupReference('cmbApprovalStatus').enable();
		}else{
			//me.lookupReference('btnSaveAuto').disable();
			me.lookupReference('checkPrintDate').setValue('');
			me.lookupReference('cmbApprovalStatus').reset();
			me.lookupReference('checkPrintDate').disable();
			me.lookupReference('cmbApprovalStatus').disable();
		}
		
	},
	onSaveAutoClick : function() {
        var me = this;
        var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
       // var invoiceGroupId = this.lookupReference('invoiceGroupListGrid').getSelection()[0].getData().invoiceGroupId;
        var checkPrintDate = me.lookupReference('checkPrintDate').getValue();
		var approvalStatus = me.lookupReference('cmbApprovalStatus').getValue();
		var isAutoMode = me.lookupReference('isAutoMode').getValue();
		var store = me.getStore('invoiceList');
		var index;
		var approvalStatusDesc;
		var checkPrintDateF;
		var isAutoModeFlag;
		var status;
		var invoiceGroupList = [];
	    var message=[];
	    var today = new Date();
        var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),today.getDate()+30, 0);
        var currentDay = new Date(today.getFullYear(), today.getMonth(),today.getDate(), 0);
        var eorId = Helper.getEorId();
        
        if (isAutoMode != null && isAutoMode == true){

        	if ((checkPrintDate == null || checkPrintDate == "" || approvalStatus == null || approvalStatus == "") && isAutoMode != null && isAutoMode == 1){
        		if ((checkPrintDate == null || checkPrintDate == "") && (approvalStatus== 1  || approvalStatus == 2)){
        			Ext.Msg.alert('Error', "Please Enter Check Print Date");
        			return;
        		}

        		if ((approvalStatus == null || approvalStatus == "") && isAutoMode != null && isAutoMode == 1){
        			Ext.Msg.alert('Error', "Please Enter Approval Status");
        			return;
        		}

        	}

        	if (checkPrintDate != null && (Helper.checkTimeBefore5pm(checkPrintDate)==true || checkPrintDate < currentDay  || checkPrintDate > lastDayOfMonth)){
        		Ext.Msg.alert('Error', 'Check Print Date is Invalid, Please select a valid Check Print Date and Save.');
        		return;
        	}
        }
		if (approvalStatus !=null){
			if(approvalStatus == 1){
				approvalStatusDesc = 'Client Approved';
				}
			else if (approvalStatus == 2){
				approvalStatusDesc = 'No Approval Required';
			}
			else{
				approvalStatusDesc = ""
			}
		}
		if (checkPrintDate !=null){
			checkPrintDateF = Ext.Date.format(checkPrintDate, 'Y-m-d');			
		}
		if (isAutoMode !=null){
			isAutoModeFlag = isAutoMode == 1 ? 'Y' : 'N';
		}
		
		var invoiceGroups = "";
		for (var i = 0; i < selectedRecord.length; i++ ) {
        	var jobs = {};
        	var currentForm = me.lookupReference('invoiceGroupForm').getValues();
        	var creditTerms= selectedRecord[i].get('creditTerms').toUpperCase();
        	var bankId = Helper.getBankId(selectedRecord[i].get('officeId'), eorId, selectedRecord[i].get('invoiceGroupId'));
        	var status = selectedRecord[i].getData().invoiceGroupStatus.toUpperCase();
        	
        	if(isAutoModeFlag =='Y' && (status == 'READY TO PRINT' || status == 'PROCESSED-CP(H)' || status == 'SENT TO GL')) {
        		message.push(selectedRecord[i].get('invoiceGroupId') + " - Status "+ status + " not allowed to save auto fields");
        	}
        	
        	if(isAutoModeFlag =='Y' &&(bankId==null || bankId == '')){
        		message.push(selectedRecord[i].get('invoiceGroupId') + " - Bank is not mapped to selected record's office location");
        	}
        	
        	
            if(isAutoModeFlag =='Y' && approvalStatus != 3 &&(
            		((creditTerms=='COD CK' || creditTerms=='COD EFT') && selectedRecord[i].get('isAchDebitApproved')==0)
            		||(creditTerms=='COD ACH' && selectedRecord[i].get('isAchDebit')==0))) {
            	status='Error';
				message.push(selectedRecord[i].get('invoiceGroupId') + ' - Invalid approval status for COD credit terms batches')
            	
			}else {
				
				if (selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'ERRORED' && selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'RUNNING'
    	            && selectedRecord[i].get('invoiceGroupStatus').toUpperCase() != 'QUEUE'){
    		            if (invoiceGroups.length > 1){
    	                    invoiceGroups += ',';
    	                }
    		            invoiceGroups += selectedRecord[i].get('invoiceGroupId');
    				}
    				else{
    					 Ext.Msg.alert('Error', 'Cannot perform Save auto as few invoices having Errored/Running/Queue Status');
    					 return;
    				}
			} 
        }
		 if (message.length > 0){
				var conslodatedMsg='';
				var index;
				for (var i = 0; i < message.length; i++ ) {
					conslodatedMsg += message[i]+'</br>';
					index = invoiceGroupList.indexOf(message[i].split('-')[0].trim());
					if(index > 0){
						invoiceGroupList.splice(index, 1);
					}         		
				}
				Ext.Msg.alert('Error',  conslodatedMsg);
				return;
		 	}
        
		for (var i = 0; i < selectedRecord.length; i++ ) {
        	var jobs = {};
        	var currentForm = me.lookupReference('invoiceGroupForm').getValues();
        	var creditTerms= selectedRecord[i].get('creditTerms').toUpperCase();
        	var bankId = Helper.getBankId(selectedRecord[i].get('officeId'), eorId, selectedRecord[i].get('invoiceGroupId'));
        	var status = selectedRecord[i].getData().invoiceGroupStatus.toUpperCase();
        
			 index = store.findExact('invoiceGroupId', selectedRecord[i].get('invoiceGroupId'));
				if(index >= 0) {
					store.getAt(index).set('approvalStatus',approvalStatusDesc);
					store.getAt(index).set('checkPrintDate',checkPrintDateF);
					store.getAt(index).set('isAutoMode',isAutoModeFlag);
					store.getAt(index).commit();
				}
	        	//jobs = currentForm;
	    		jobs.eorId = eorId;
	    		jobs.clientId = selectedRecord[i].get('clientId');
	    		jobs.invoiceGroupId = selectedRecord[i].get('invoiceGroupId');
	    		jobs.updateUser = Helper.getLoginUserId(),
	    		jobs.payDate = selectedRecord[i].get('payDate'),
	    		jobs.checkPrintDate = checkPrintDateF,
	    		jobs.approvalStatus = approvalStatus,
	    		jobs.invoiceGroups = invoiceGroups,
	    		jobs.isAutoMode = isAutoMode==1 ? 'Y' : 'N',
	    		jobs.officeId = selectedRecord[i].get('officeId');
	    		jobs.status = selectedRecord[i].get('invoiceGroupStatus'),
	    		invoiceGroupList.push(jobs);
        	}
        Helper.showProgressWin('Saving...', 'Please wait...');
        Ext.Ajax.setTimeout(6000000);
        Ext.Ajax.request({
            url : 'gtnController/saveInvoiceAutoFields',
            method : 'POST',
            jsonData: invoiceGroupList,
            success : function(response) {
                Ext.Msg.alert('Message', 'Auto fields updated successfully!');
                me.onRefreshBtnClick();
                me.lookupReference('btnInvSaveAuto').disable();
                me.lookupReference('checkPrintDate').setValue('');
				me.lookupReference('cmbApprovalStatus').reset();
                Ext.MessageBox.hide();
                //view.destroy();
            },
            failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
					me.onRefreshBtnClick();
				}else{
					Ext.Msg.alert('Error', 'Failed to save Auto fields.');
				}
            }
        });
    },

	uploadInvoice : function(serviceUrl, paramsObject) {
		var me = this;
		Ext.Ajax.request({
			url : serviceUrl,
			timeout : 6000000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var obj = Ext.decode(response.responseText);
					if(obj.msg!=null){
						Ext.Msg.alert(obj.status, obj.msg);
						if(obj.status=='Success'){
						function hide_message() {
						    Ext.defer(function() {
						        Ext.MessageBox.hide();
						    }, 10000);
						}
						hide_message();
					}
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
				}
			}
		});
	},
	
			onDateAfterRender: function(field, eOpts){
				var today = new Date();
				var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),today.getDate()+30, 0);
				field.setMaxValue(lastDayOfMonth); 
			},
			onApproveBtnClick: function (){
				    var me = this;
				    var count =0;
				    var invGrpIdList = [{}];
				    invGrpIdList.length = 0;
					var errorMsg = "Cannot APPROVE batch(es) due to invalid statuses (Errored, Running, Queue, and Processed-CP), Auto Check Print batch(es), Approved batch(es), and/or Reissue batch(es).";
                    var selectedRecord = me.lookupReference('invoiceGroupListGrid').getSelectionModel().getSelection();
				for(var i = 0; i < selectedRecord.length; i++){
					if(selectedRecord[i].data.isAutoMode != 'Y' && selectedRecord[i].data.invoiceGroupStatus != 'Processed-cp(H)'&& selectedRecord[i].data.invoiceGroupStatus.toUpperCase() != "QUEUE" &&
					   selectedRecord[i].data.batchType  != "Reissue-Checks" && selectedRecord[i].data.invoiceGroupStatus.toUpperCase() != "RUNNING" && selectedRecord[i].data.approvalStatus != 'Approved' && selectedRecord[i].data.invoiceGroupStatus != 'Errored' ){
						invGrpIdList[i] = selectedRecord[i].id;
						count++;
						}
				   } if(count== selectedRecord.length){
						var getApproveStore = me.getStore('saveApproved');
					    getApproveStore.getProxy().setExtraParams({
						updateBy : Helper.getLoginUserId(),
						invoiceGroupIdList : invGrpIdList
					    });
					    getApproveStore.load(function(records, operation, success) {
							if (success) {
								me.onRefreshBtnClick();
							}
					    });
					    }else{
							Helper.showMessage('Error',errorMsg, null, Ext.MessageBox.ERROR);
					}
			  }
			  		
});
