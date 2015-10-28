/*
 * Batch - Timecards detail viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-timecard-viewctrl',
					requires : [
							'CapsPay.view.mainview.batch.timecards.EorEmployeeMatchWin',
							'CapsPay.view.mainview.batch.timecards.NoteWin',
							'CapsPay.view.mainview.batch.timecards.MoveTimecardWin',
							'CapsPay.view.mainview.batch.timecards.ChangeLocationWin' ],
					onSaveBtnClick : function(btn) {
						// write code for save
					},
					onClearBtnClick : function(btn) {
						this.lookupReference('timecardForm').reset();
					},
					onEmployeeBtnClick : function(btn) {
						// write code for employee
					},
					onEorEmployeeBtnClick : function(btn) {
						// write code for eor-emp
					},
					onMatchBtnClick : function(btn) {
						Ext.create('CapsPay.view.mainview.batch.timecards.EorEmployeeMatchWin');
					},
					onComputeBatchBtnClick : function(btn) {
						// write code for compute batch
					},
					onCalcBillingBtnClick : function(btn) {
						// write code for calculate billing
					},
					onTCReportBtnClick : function(btn) {
						// write code for tc report
					},
					onAuditReportBtnClick : function(btn) {
						// write code for audit report
					},
					onPointZeroBtnClick : function(btn) {
						// write code for point zero
					},
					onPreInvoiceBtnClick : function(btn) {
						// write code for preinvoice
					},
					onApproveBatchBtnClick : function(btn) {
						// write code for approve batch
						var me = this;
						Helper.showConfirmation(
								'Are you sure you want to approve this batch?',
								'Confirm', me.approveBatch);
					},
					onRejectBatchBtnClick : function(btn) {
						// write code for reject batch
					},
					onReOpenBatchBtnClick : function(btn) {
						// write code for reopen batch
					},
					onReceivedByCapsBtnClick : function(btn) {
						// write code for received by caps
						var me = this;
						Helper
								.showConfirmation(
										'Are you sure you want to mark the batch as submitted to CAPS?',
										'Confirm', me.submitToCaps);
					},
					onLookupEmployeeBtnClick : function(btn) {
						// write code for look up employee
					},
					onTimecardSaveBtnClick : function(btn) {

					},
					onShowErrorsBtnClick : function(btn) {
						// write code for show errors
						Ext.create('Ext.window.Window', {
							width : 400,
							height : 400,
							autoShow : true,
							scrollable : true,
							modal : true,
							title : 'Calc Billing Messages',
							items : [ {
								xtype : 'label',
								reference : 'lblErrors'
							} ]
						});
					},
					onNewTimecardBtnClick : function(btn) {
						// write code for new timecard
					},
					onNewHourcardBtnClick : function(btn) {
						// write code for new hour card
					},
					onEditTimecardBtnClick : function(btn) {
						// write code for edit timecard
					},
					onDeleteTimecardBtnClick : function(btn) {
						// write code for delete time card
						var me = this;
						Helper
								.showConfirmation(
										'Are you sure you want to delete this timecard from the batch?',
										'Confirm', me.deleteTimecard);
					},
					onNotesBtnClick : function(btn) {
						// write code for notes
						Ext.create('CapsPay.view.mainview.batch.timecards.NoteWin');
					},
					onMoveCardsBtnClick : function(btn) {
						// write code for move cards
						Ext.create('CapsPay.view.mainview.batch.timecards.MoveTimecardWin');
					},
					onChangeLocationBtnClick : function(btn) {
						// write code for change location
						Ext.create('CapsPay.view.mainview.batch.timecards.ChangeLocationWin');
					},
					onSearchBtnClick : function(btn) {
						// write code for search button click
					},
					deleteTimecard : function(btn) {
						if (btn === 'yes') {
							// Showing the progress bar
							Helper.showProgressWin('Updating, please wait...',
									'Updating...');

							// Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						} else {
							return;
						}
					},
					approveBatch : function(btn) {
						if (btn === 'yes') {
							//Showing the progress bar			
							Helper.showProgressWin('Updating, please wait...',
									'Updating...');

							//Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						} else {
							return;
						}
					},
					submitToCaps : function() {
						if (btn === 'yes') {
							//Showing the progress bar			
							Helper.showProgressWin('Updating, please wait...',
									'Updating...');

							//Hide the progress bar upon success of operation
							Ext.MessageBox.hide();
						} else {
							return;
						}
					}
				});
