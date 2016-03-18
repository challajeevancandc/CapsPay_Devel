/*
 * Batch - Timecards detail viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.mainview.batch.timecards.TimecardController', {
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-timecard-viewctrl',
					requires : [
							'CapsPay.view.mainview.batch.timecards.EorEmployeeMatchWin',
							'CapsPay.view.mainview.batch.timecards.NoteWin',
							'CapsPay.view.mainview.batch.timecards.MoveTimecardWin',
							'CapsPay.view.mainview.batch.timecards.ChangeLocationWin'],
					
					//Function open respective timecard based upon timecard type on double click
					openTimeCardDetail : function(view, record, item, index, e, eOpts) {
                        // To Open hourcard Detail window
                        var me = this;
                        sessionStorage.setItem('fromTimecardScreen', true );
                        if(Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
                            Helper.showMessage("Error", "Hourcards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
                        } else {
                        	Helper.setTimecardType(record.get('timecardType'));
                            if(record.get('timecardType') == 'HRC') {
                              //Close timecard window if exists
        					   me.closeTimecardScreenIfExists();
                               //Open hourcard view
                               me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'),Helper.getBatchId(),"HRC", record.get('previousTimecardType'), 0);
                               // Get hourcard controller
       						   var hourcardView = Ext.ComponentQuery.query('#Timecard')[0];
                               var hourcardController = hourcardView.getController();
                               //Load hourcard detail
                               Helper.showProgressWin('Loading...','Please wait...');
                               hourcardController.loadHourcard(record.get('timecardHeaderId'), record.get('batchStatus'), hourcardController);
                            }
                           
                            if(record.get('timecardType') == 'CREW' || record.get('timecardType') == 'CREW2' || record.get('timecardType') == 'VENUE' || record.get('timecardType') == '7DSAG' || record.get('timecardType') == '7S') {
                               //Close timecard window if exists
         					   me.closeTimecardScreenIfExists();
         					  //Open crewtimecard view
                               me.openTimecard(record.get('timecardHeaderId'), record.get('timecardHeaderId'),Helper.getBatchId(),"CREW", record.get('previousTimecardType'), 0);
                               // Get crewtimecard controller
       						   var crewTimecardView = Ext.ComponentQuery.query('#Timecard')[0];
                               var crewTimecardController = crewTimecardView.getController();
                               //Load crewtimecard detail
                               Helper.showProgressWin('Loading...','Please wait...');
                               crewTimecardController.timecardType = record.get('timecardType').toUpperCase();
                               crewTimecardController.loadExistingTimecard(record.get('timecardHeaderId'), record.get('timecardType').toUpperCase(), 'Read');
                            }
                            
                            if(record.get('timecardType') == '1S') {
                            	//for sag and extra card
                            }
                        }
	                },	
					onSaveBtnClick : function(btn) {
						var me = this;
						me.saveTimecardDetails();
					},
					saveTimecardDetails :function() {
						var me = this;
						var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
						var projectEmployeeId  = null;
						var timecardHeaderId  = null;
						if (me.lookupReference('timecardGrid').getSelectionModel() != undefined) {
							var selectedRecord  = me.lookupReference('timecardGrid').getSelectionModel().getSelection()[0].data;
							projectEmployeeId = selectedRecord.projectEmployeeId;
							timecardHeaderId  = selectedRecord.timecardHeaderId;
						}
						var occupationId = me.lookupReference('occupationCodeCmb').getValue();
						var checkMemo = me.lookupReference('checkMemoTxt').getValue();
						var paramsObject = {
								batchId : batchId,
								projectEmployeeId : projectEmployeeId,
								occupationId : occupationId,
								timecardHeaderId : timecardHeaderId,
								checkMemo : checkMemo,
								updateUser : Helper.getLoginUserId() 
						};
						Helper.sendAjaxRequest(me, 'timecardController/saveOrUpdateProjectEmployeeDetails', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), false, '');
					},
					onClearBtnClick : function(btn) {
						this.lookupReference('timecardForm').reset();
					},
					onEmployeeBtnClick : function(btn) {
						var me = this;
						Helper.showScreen("Project Employees ","Project Employees ", "table-icon",'project-projectemployee', me); 
					},
					onEorEmployeeBtnClick : function(btn) {
						var me = this;
						Helper.showScreen("EOR Employee ","EOR Employee ", "table-icon",'eor-eoremployee', me); 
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
						var me = this;
						var process = "Approve";
						var timecardscount = me.lookupReference('timecardGrid').getStore().getCount();
						var batchType = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchType');
						if (timecardscount < 1 && batchType != 'FeeOnly') {
							Helper.showMessage("Error", "There are no timecards in this Batch and the Batch Type is not Fee Only.", btn, Ext.MessageBox.ERROR);
						} else {
							Helper.showConfirmation('Are you sure you want to approve this batch?', 'Confirm', me.approveBatch);
							Ext.Msg.show({
								title :'Confirm',
								msg : 'Are you sure you want to approve this batch?',
								buttons : Ext.Msg.YESNO,
								icon : Ext.Msg.QUESTION,
								fn :  function(btn) {
									if (btn === 'yes') {
										me.updateBatch(me, process);
										me.getTimecardList();
									} else {
										return;
									}
								}
							});
						}
					},
					onReOpenBatchBtnClick : function(btn) {
						var me = this;
						var process = "ReOpen";
						Helper.showConfirmation('Are you sure you want to re-open this batch?', 'Confirm', me.reOpenBatch);
						Ext.Msg.show({
							title :'Confirm',
							msg : 'Are you sure you want to re-open this batch?',
							buttons : Ext.Msg.YESNO,
							icon : Ext.Msg.QUESTION,
							fn :  function(btn) {
								if (btn === 'yes') {
										me.updateBatch(me, process);
										me.getTimecardList();
								} else {
									return;
								}
							}
						});
					},
					updateBatch : function(me, process) {
						var me = this;
						var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
						var paramsObject = {
								batchId : batchId,
								updateUser : Helper.getLoginUserId(),
								batchStatus : me.lookupReference('hiddenBatchStatus').getValue(),
								isFlagged : me.lookupReference('dspFlagged').getValue() <= 0 ? 0 : 1,
								isErrored : me.lookupReference('dspErrors').getValue() <= 0 ? 0 : 1,
								isContainTimecards : me.lookupReference('dspTimecards').getValue()  <= 0 ? 0 : 1,
								isZeroGross :  me.lookupReference('dspTotalGross').getValue()  <= 0 ? 1 : 0,
								action : process
						};
						Helper.sendAjaxRequest(me, 'timecardController/updateBatch', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), false, '');
					},
					reloadGrid : function(grid, form){
						grid.getStore().reload();
					},
					onRejectBatchBtnClick : function(btn) {
						// write code for reject batch
					},
					
					onReceivedByCapsBtnClick : function(btn) {
						var me = this;
						var process = "SubmitToCaps";
						Helper.showConfirmation('Are you sure you want to re-open this batch?', 'Confirm', me.reOpenBatch);
						Ext.Msg.show({
							title :'Confirm',
							msg : 'Are you sure you want to re-open this batch?',
							buttons : Ext.Msg.YESNO,
							icon : Ext.Msg.QUESTION,
							fn :  function(btn) {
								if (btn === 'yes') {
										me.updateBatch(me, process);
										me.getTimecardList();
								} else {
									return;
								}
							}
						});
					},
					onLookupEmployeeBtnClick : function(btn) {
						var me = this;
						var firstName = me.lookupReference('firstName');
						var lastName = me.lookupReference('lastName');
						var ssn = me.lookupReference('ssn');
						if (firstName == undefined && lastName == undefined && ssn == undefined) {
							Helper.showMessage("", "To search for an employee, you must enter a partial name or SSN", btn, Ext.MessageBox.ERROR);
						} else{
							Helper.showScreen("Project Employees ","Project Employees ", "table-icon",'project-projectemployee', me); 
						}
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
					closeTimecardScreenIfExists : function() {
						//Get Tabpanel Object
						var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
						//Get timecard view
						var timecardView = Ext.ComponentQuery.query('#Timecard', tabPanel)[0];
						if(timecardView != undefined) {
							timecardView.destroy();
						}
					},
					onNewTimecardBtnClick : function(btn) {
						//Write code for new timecard
						var me = this;
						//Close timecard window if exists
						me.closeTimecardScreenIfExists();
						sessionStorage.setItem('fromTimecardScreen', true );
						if(Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
							Helper.showMessage("Error", "Timecards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
						} else {
							if(Helper.getBatchType().toUpperCase() == "EXTRAS") {
								me.openTimecard("-1", "-1",Helper.getBatchId(),"1DSAG", "", 0);
							} else {
								if(Helper.isVenueClient()) {
									me.openTimecard("-1", "-1",Helper.getBatchId(),"VENUE", "", 0);
								} else {
									me.openTimecard("-1", "-1",Helper.getBatchId(),"CREW", "", 0);
								}
							}
						}
					},
					onGridRecordSelect : function (view, selectedRecord, item, index, event, eOpts ) {
						var me = this;
						me.currentForm = me.lookupReference('timecardForm');
						var computeBatchBtn = Ext.ComponentQuery.query('button[text="Compute Batch"]', me.getView())[0];
						var matchBtn = Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0];
						var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]', me.getView())[0];
						var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]', me.getView())[0];
						var deleteTimecardBtn = Ext.ComponentQuery.query('button[text="Delete Timecard"]', me.getView())[0];
						var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0];
						var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0];
						var employeeBtn = Ext.ComponentQuery.query('button[text="Employee"]', me.getView())[0];
						var eorEmpBtn = Ext.ComponentQuery.query('button[text="Eor-Emp"]', me.getView())[0];
						var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]', me.getView())[0];
						var lookupEmployeeBtn = me.lookupReference('lookupEmployeeBtn');
						
						var batchStatus = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchStatus');
	            		var isEtcBatch =  Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('isEtcBatch');
						if(selectedRecord != undefined) {
							//me.currentForm.loadRecord(selectedRecord);
							me.loadOccupationcodeList(selectedRecord.get('projectEmployeeId'), selectedRecord);
							
							notesBtn.setHidden(false);
							employeeBtn.setHidden(false);
							eorEmpBtn.setHidden(false);
							
							if (batchStatus == "Open" || (batchStatus == "Submitted" && isEtcBatch == 0) || ( batchStatus == "InReview" && isEtcBatch == 1)) {
								editTimecardBtn.setHidden(false);
								deleteTimecardBtn.setHidden(false);
								matchBtn.setHidden(false);
								lookupEmployeeBtn.setDisabled(true);
								moveCardsBtn.setHidden(false);
								changeLocationBtn.setHidden(false);
								if(batchStatus == "Submitted" && isEtcBatch == 0) {
									displayReportBtn.setHidden(true);
								}
							} else if (batchStatus == "Submitted" && isEtcBatch == 1) {
								matchBtn.show();
								matchBtn.setDisabled(true);
								notesBtn.setHidden(true);
								employeeBtn.setHidden(true);
								eorEmpBtn.setHidden(true);
								computeBatchBtn.setHidden(true);
							}
							if (batchStatus == "Approved" && isEtcBatch == 1) {
								matchBtn.show();
								matchBtn.setDisabled(false);
							}
						}
					},
					loadOccupationcodeList : function (projectEmployeeId, selectedRecord) {
						var me = this;
						var occupationCodeListStore = me.getStore('occupationCodeList');
						occupationCodeListStore.getProxy().setExtraParams({
							'projectEmployeeId' : projectEmployeeId
						});
						occupationCodeListStore.load(function(records, operation, success) {
							if(success) {
								if(me.lookupReference('timecardForm')) {
									me.lookupReference('timecardForm').loadRecord(selectedRecord);
								}
									
							}
							
						});
					},
					
					openTimecard : function (payCardId, timecardId, batchId, timecardType, previousTimecardType, onlyFlagged) {
						var me = this;
						//var timecardType = "C";
						Helper.setExternalUse(false);
						if ((timecardType.toUpperCase() == "HRC") && !(Helper.getExternalUse())) {
							timecardType = "HRC";
						} else if ((timecardType.toUpperCase() == "1DSAG") || (previousTimecardType.toUpperCase() == "1DSAG") ) {
							//timecardType = "1S";
							timecardType = "1DSAG";
						} else {
							if ((timecardType.toUpperCase() == "7DSAG") || (previousTimecardType.toUpperCase() == "7DSAG")) {
								//timecardType = "7S";
								timecardType = "7DSAG";
							} else {
								if ((timecardType.toUpperCase() == "CREW") || (previousTimecardType.toUpperCase() == "CREW")) {
									//timecardType = "C";
									timecardType = "CREW";
								} else {
									if((timecardType.toUpperCase() == "VENUE") || (previousTimecardType.toUpperCase() == "VENUE")) {
										timecardType = "VENUE";
									} else {
										//timecardType = "C2";
										timecardType = "CREW2";
									}
								}
							}
						}
						// Get workers compensation
						var wComp = "";
						if( (Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().wcompTypeCode != null) ) {
							wComp = Helper.getCurrentClientData().wcompTypeCode;
						}
						if( (Helper.getCurrentProjectData() != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode != null) && (Helper.getCurrentProjectData().workersCompensationTypeCode.length > 0) ) {
							wComp = Helper.getCurrentProjectData().workersCompensationTypeCode;
						}
						
						// Get clientType
						var clientType = "";
						if( (Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().clientType != null) ) {
							clientType = Helper.getCurrentClientData().clientType;
						}
						//Get premiumOtType 
						var premiumOtType = "1";
						if( (Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().ignorePremiumOt != null) ) {
							premiumOtType = Helper.getCurrentClientData().ignorePremiumOt;
						}
						
						var forceNoFringeCalculation = "0";
						if( (Helper.getCurrentClientData() != null) && (Helper.getCurrentClientData().isForceNoFringeCalc != null) ) {
							forceNoFringeCalculation = Helper.getCurrentClientData().isForceNoFringeCalc;
						}
						
						// Get HideGross
						var isHideGross = this.isHideGross() ? "1" : "0";
						
						var projectSpecialRule = "";
						var venueUseShowMaint = "";
						var allowEmployeePunches = "0";
						if (Helper.getCurrentClientData() != null) {
							if (Helper.getCurrentClientData().projectSpecialRule != null) {
								projectSpecialRule = Helper.getCurrentClientData().projectSpecialRule ;
							}
							if (Helper.getCurrentClientData().isUseShowMaint != null) {
								venueUseShowMaint = Helper.getCurrentClientData().isUseShowMaint ;
							}
							if (Helper.getCurrentClientData().isAllowEmployeePunch != null) {
								allowEmployeePunches = Helper.getCurrentClientData().isAllowEmployeePunch ;
							}
						}
						
						var authSplitScreenPct = Permission.isUserPermitable("TcSplitScreenPct") ? "1" : "0";
						var authSplitScreenUnits = Permission.isUserPermitable("TcSplitScreenUnits") ? "1" : "0";
						// store timecard information
						sessionStorage.setItem("tc_userId", Helper.getLoginUserId());
						sessionStorage.setItem("tc_userType", Helper.getUserType());
						sessionStorage.setItem("tc_payCardId", payCardId);
						sessionStorage.setItem("tc_timecardId", timecardId);
						sessionStorage.setItem("tc_projectId", Helper.getProjectId());
						sessionStorage.setItem("tc_isCfwtExempt", Helper.getCurrentProjectData().isCfwtExempt);
						sessionStorage.setItem("tc_optionToWaiveMp", Helper.getCurrentProjectData().isOptionToWaiveMP);
						sessionStorage.setItem("tc_clientId", Helper.getClientId());
						sessionStorage.setItem("tc_eorId", Helper.getEorId());
						sessionStorage.setItem("tc_contractType", Helper.getContractType());
						sessionStorage.setItem("tc_batchNumber", batchId);
						sessionStorage.setItem("tc_timecardType", timecardType);
						sessionStorage.setItem("tc_wComp", wComp);
						sessionStorage.setItem("tc_clientType", clientType);
						sessionStorage.setItem("tc_projectSpecialRule", projectSpecialRule);
						sessionStorage.setItem("tc_allowEmployeePunches", allowEmployeePunches);
						sessionStorage.setItem("tc_onlyFlagged", onlyFlagged);
						sessionStorage.setItem("tc_isHideGross", isHideGross);
						sessionStorage.setItem("tc_premiumOtType", premiumOtType);
						sessionStorage.setItem("tc_authSplitScreenPct", authSplitScreenPct);
						sessionStorage.setItem("tc_authSplitScreenUnits", authSplitScreenUnits);
						sessionStorage.setItem("tc_venueUseShowMaint", venueUseShowMaint);
						sessionStorage.setItem("tc_batchType", Helper.getBatchType());
						sessionStorage.setItem("tc_forceNoFringeCalculation", forceNoFringeCalculation);
						sessionStorage.setItem("tc_timecardSearchEorEmployee", Helper.getTimecardSearchEorEmployee());
						sessionStorage.setItem("tc_isMasterAdmin", Permission.getIsMasterAdmin() ? 1: 0);
						sessionStorage.setItem("tc_editFringe", Permission.isUserPermitable("EditFringe") ? "1" : "0");
						sessionStorage.setItem("tc_isTimecardPermission", Permission.isUserAuthorized("PcWorkBatch" , null) ? "1" : "0");
						Helper.setTimecardType(timecardType);
						// set computed flag of timecard
						this.setComputeFlag(false);
						// refresh work batch 
						//this.setOnFocus();
						
						timecardOpenedTime = new Date().getTime();
						
//						var windowName = "timecard";
						if ("bx" == payCardId) {
							windowName = "batchcalc";
						}
						/*// build queryString to open timecard screen
						var url = "Timecard.html?" + encodeURIComponent("windowName")+ "="+ encodeURIComponent(windowName);
						window.open (url,windowName);*/
						
						// new code to open hourcard as tabitem instead of browser tab
						if(timecardType == 'HRC') {
							Helper.showScreen("Timecard", "HourTimecard", '', 'batch-hourtimecard', me, '');
						} else if(timecardType == 'C' || timecardType == 'CREW') {
							Helper.showScreen("Timecard", "CrewTimecard", '', 'crewtimecard', me, '');
						} else if(timecardType == "VENUE") {
							Helper.showScreen("Timecard", "Venue", '', 'crewtimecard', me, '');
						} else if(timecardType == "CREW2" || timecardType == 'C2') {
							Helper.showScreen("Timecard", "CREW2", '', 'crewtimecard', me, '');
						} else if(timecardType == "7DSAG" || timecardType == "7S") {
							Helper.showScreen("Timecard", "7DSAG", '', 'crewtimecard', me, '');
						} else if(timecardType == "1S") {
							//Helper.showScreen("Timecard", "Extra", '', 'crewtimecard', me, '');
						}
						
						
					},
								
					/*
					setOnFocus : function() {
						var me = this;
						window.onfocus = function () {
							try {
								me.computeOnFocus();
							} catch(err) {
								txt="There was an error on this page.\n\n";
						  		txt+="Error description: " + err.description + "\n\n";
						  		txt+="Click OK to continue.\n\n";
						  		alert(txt);
							}
						};
						
					},*/
					
					/*
					 * Set a sessionStorage for the compute flag.
					 */
					setComputeFlag : function(flag) {
						var strFlag = "N";
						if (flag) {
							strFlag = "Y";
						}
						sessionStorage.setItem("tc_computeFlag", strFlag);
					},
					
					/*
					 * return true if the compute tc_computeFlag is set to 'y'
					 */
					isComputed : function() {
						var isComputed = false;
						var computed = sessionStorage.getItem("tc_computeFlag");
						if ((computed != null) && (computed.length > 0) && (computed == "Y")) {
							isComputed = true;
						}
						return isComputed;
					},
					
					/*
					 * when the window gets focus.
					 * Before transfering to the timecard window, the compute sessionStorage is set to 'no'.
					 * The timecard sets the compute sessionStorage to 'yes' on every compute.
					 * If the window gets focus and the compute flag is 'yes', then the 'workBatch' aka 'timecards' screen 
					 * is shown and the list is refreshed. 
					 */
					computeOnFocus : function() {
						var me = this;
						var timeNow = new Date().getTime();
						if(((timeNow - timecardOpenedTime) > 5000) && (me.isComputed() && (Helper.getBatchId() != null) && (Helper.getBatchId().length > 0))) {
							//show work batch screen
							Helper.showScreen("Timecards","Timecards", "timecards-icon",'batch-timecard',me);
							//Get Tabpanel Object
							var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
							var timecardScreenView = Ext.ComponentQuery.query('#Timecards', tabPanel)[0];
							var timecardController = timecardScreenView.getController();
							// refresh the work batch(timecards screen)
							timecardController.lookupReference('timecardGrid').getStore().loadPage(1);
							// set Compute flag
							me.setComputeFlag(false);
						}
					},
					
					// close hourtimecard/crewtimecard if timmecards window close
					closeTimecardWindow : function() {
						var timecardView = Ext.ComponentQuery.query('#Timecard')[0];
						if(timecardView != undefined)
						timecardView.destroy();
					},
					
					isHideGross : function(currentClientData) {
						var isHideGross = false;
						if ((currentClientData != null)
						&& (currentClientData.hideGrossFromProjectUser != null)
						&& (currentClientData.hideGrossFromProjectUser == "1")
						&& (Helper.isProjectUser())) {
							isHideGross = true;
						}
						return isHideGross;
					},
					
					onNewHourcardBtnClick : function(btn) {
						// write code for new hour card
						var me = this;
						sessionStorage.setItem('fromTimecardScreen', true );
						if(Helper.getBatchType().toUpperCase() == "FeeOnly".toUpperCase()) {
							Helper.showMessage("Error", "Hourcards are not allowed in Batch Type - Fee Only.", btn, Ext.MessageBox.ERROR);
						} else {
							//Close timecard window if exists
							me.closeTimecardScreenIfExists();
							// open hourcard view
							me.openTimecard("-1", "-1",Helper.getBatchId(),"HRC", "", 0);
						}
					},
					onEditTimecardBtnClick : function(btn) {
						// write code for edit timecard
						sessionStorage.setItem('fromTimecardScreen', true );
						var me = this;
						var selectedTimecardRecord = me.lookupReference('timecardGrid').getSelection()[0];
						if ((selectedTimecardRecord != null) && (selectedTimecardRecord.get('paycardId') != null) && (selectedTimecardRecord.get('paycardId').length > 0)) {
							me.openTimeCard(selectedTimecardRecord.get('paycardId'), selectedTimecardRecord.get('timecardHeaderId'), Helper.getBatchId(), selectedTimecardRecord.get('timecardType'), selectedTimecardRecord.get('prevTimecardType') , 0);
						}
					},
					onDeleteTimecardBtnClick : function(btn) {
						// write code for delete time card
						var me = this;
						var batchStatus = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchStatus');
						var numOfTimecards = me.lookupReference('timecardGrid').getSelection().length;
						var msg = "Are you sure you want to delete";
						
						if (numOfTimecards > 1) {
							msg = msg + " these "+numOfTimecards+" timecards from the batch?";
						} else {
							msg = msg + " this timecard from the batch?";
						}
						
						if (batchStatus == 'Open') {
							Helper.showConfirmation(msg, 'Confirm', me.deleteTimecard);
							Ext.Msg.show({
								title :'Confirm',
								msg : msg,
								buttons : Ext.Msg.YESNO,
								icon : Ext.Msg.QUESTION,
								fn :  function(btn) {
									if (btn === 'yes') {
										me.deleteTimecard();
									} else {
										return;
									}
								}
							});
						}
					},
					
					/**
					 * Check status is Open only.
					 *
					 * @return true, if successful
					 */
					checkStatusOpenOnly : function() {
						var batchStatus = true;
						if (!Helper.isOpen(batchStatus)) {
							batchStatus = false;
							Helper.showMessage("Error", "This action is not valid - the batch status is not 'open'", null, Ext.MessageBox.ERROR);
						}
						return batchStatus;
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
						var me = this;
						me.getTimecardList();
					},
					deleteTimecard : function(btn) {
						var me = this;
						var timecards = me.lookupReference('timecardGrid');
						var json = [];
		    			var selectedId = "";
		    			
		    			for(var i =0 ; i < timecards.getSelection().length ; i++) {
			                if (timecards.getSelection()[i].get('timecardHeaderId')) {
			                    if (selectedId.length > 0) selectedId += ',';
			                    selectedId += timecards.getSelection()[i].get('timecardHeaderId');
			                    json[i] = timecards.getSelection()[i].get('timecardHeaderId'); 
			                }
			            }
		    			
						if (selectedId != null && selectedId != "") {
							var paramsObject = {
									timecardHeaderIds : selectedId,
									updateUser : Helper.getLoginUserId()
							};
							Helper.sendAjaxRequest(me, 'timecardController/deleteTimecards', paramsObject, me.lookupReference('timecardForm'), me.lookupReference('timecardGrid'), true, '');
						}
					},
					
					submitToCaps : function() {
						if (btn === 'yes') {
							Helper.showProgressWin('Updating, please wait...',
									'Updating...');
							Ext.MessageBox.hide();
						} else {
							return;
						}
					},
					onRefreshBtnClick : function(btn) {
	            		var me = this;
	            		var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
	            		var batchType = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchType');
	            		var batchStatus =  Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('batchStatus');
	            		var isEtcBatch =  Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getSelectedRecord().get('isEtcBatch');
	            		me.lookupReference('cbFlagged').setValue(false);
						me.lookupReference('cbErrors').setValue(false);
						me.lookupReference('cbNotes').setValue(false);
						me.lookupReference('timecardForm').reset();
	            		me.lookupReference('timecardGrid').getStore().loadPage(1);
	            		me.manageToolbarButtons(isEtcBatch, batchType, batchStatus, headerBatchId);
	            	},
					getTimecardList : function() {
						Helper.showProgressWin('Loading, please wait...', 'Loading..');
						var me = this;
						var headerBatchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
						var isShowFlagged = me.lookupReference('cbFlagged').getValue();
						var isShowErrored = me.lookupReference('cbErrors').getValue();
						var isShowNotes = me.lookupReference('cbNotes').getValue();
						var timecardListStore = me.getStore('timecardList');
						//load timecards list
						if (headerBatchId > 0) {
							timecardListStore.getProxy().setExtraParams({
								'batchId' : headerBatchId,
								'isShowFlagged' : isShowFlagged == false ? null : 1,
								'isShowErrored' : isShowErrored == false ? null : 1,
								'isShowNotes' : isShowNotes == false ? null : 1,
								'isClientUser' : Helper.isClientUser() == false ? 0 : 1
							});
							timecardListStore.load();
							//timecard details
							var isClientUser = Helper.isClientUser() == false ? 0 : 1;
							var timecardDetailStore = Helper.getStoreObject('timecardController/getTimecardHeaderDetails','CapsPay.model.batch.Timecard',{'batchId' : headerBatchId, 'isClientUser' : isClientUser} ,false);
							
							// Set header details
							timecardDetailStore.load(function(records, operation,success) {
								if (success) {
									/*//hide the progress window
									Ext.MessageBox.hide();*/
									var timecardDetail = Ext.decode(operation._response.responseText);
									if (me.lookupReference('dspTimecards') != undefined) {
										me.lookupReference('dspTimecards').setValue(timecardDetail.timecardCount);
									}
									me.lookupReference('dspTotalGross').setValue(Ext.util.Format.number(timecardDetail.batchTotalGross , '0,000.00')+"     "+"X");
									me.lookupReference('dspTotalEstimated').setValue(Ext.util.Format.number(timecardDetail.batchTotalEstimatedGross , '0,000.00'));
									me.lookupReference('dspFlagged').setValue(timecardDetail.batchFlaggedCount);
									me.lookupReference('dspErrors').setValue(timecardDetail.batchErrorCount);
									me.lookupReference('dspDueDate').setValue(Ext.util.Format.date(Ext.util.Format.date(new Date(timecardDetail.dueDate), Helper.getDefaultDateTimeFormat()), 'm/d/Y'));
									me.lookupReference('dspCreatedDate').setValue(Ext.util.Format.date(Ext.util.Format.date(new Date(timecardDetail.createdDate), Helper.getDefaultDateTimeFormat()), 'm/d/Y'));
									
									var batchStatus = timecardDetail.batchStatus; 
									
									if (batchStatus == "Completed") {
										batchStatus = "Input Complete";
									}
									if (batchStatus == "Submitted") {
										batchStatus = "Submitted to CAPS";
									}
									if (batchStatus == "Approved") {
										batchStatus = "Review Complete";
									}
									if (batchStatus == "Sent") {
										batchStatus = "Imported";
									}
									
									if ((batchStatus == 'Pre-Invoiced' || batchStatus == 'Invoiced') && timecardDetail.invoiceGroupId != 0) {
										batchStatus = batchStatus+ " as IG "+timecardDetail.invoiceGroupId;
									}
									/*if (batchStatus == "Open" && timecardDetail.isEtcBatch == 0) {
										batchStatus = "Open / Internal-Only";
									}*/
									
									if (timecardDetail.isEtcBatch == 1) {
										me.lookupReference('titleInfo').setText(timecardDetail.batchType+" Batch "+headerBatchId+" "+batchStatus + " from ETC");
									} else {
										me.lookupReference('titleInfo').setText(timecardDetail.batchType+" Batch "+headerBatchId+" "+batchStatus);
									} 
									
									me.manageToolbarButtons(timecardDetail.isEtcBatch, timecardDetail.batchType, timecardDetail.batchStatus, headerBatchId);
								}
							});
						}
					},
					manageToolbarButtons : function(isEtcBatch, batchType, batchStatus, headerBatchId) {
						
						var me = this;
						var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
						var newHourCardBtn = Ext.ComponentQuery.query('button[text="New Hour Card"]', me.getView())[0];
						var newTimeCardBtn = Ext.ComponentQuery.query('button[text="New Timecard"]', me.getView())[0];
						var approveBatchBtn = Ext.ComponentQuery.query('button[text="Approve Batch"]', me.getView())[0];
						var computeBatchBtn = Ext.ComponentQuery.query('button[text="Compute Batch"]', me.getView())[0];
						var calcBillingBtn = Ext.ComponentQuery.query('button[text="Calc Billing"]', me.getView())[0];
						var receivedByCapsBtn = Ext.ComponentQuery.query('button[text="Received By Caps"]', me.getView())[0];
						var reOpenBatchBtn = Ext.ComponentQuery.query('button[text="ReOpen Batch"]', me.getView())[0];
						var clearBtn = Ext.ComponentQuery.query('button[text="Clear"]', me.getView())[0];
						var preInvoiceBtn = Ext.ComponentQuery.query('button[text="Pre-Invoice"]', me.getView())[0];
						var matchBtn = Ext.ComponentQuery.query('button[text="Match"]', me.getView())[0];
						var rejectBatchBtn = Ext.ComponentQuery.query('button[text="Reject Batch"]', me.getView())[0];
						var notesBtn = Ext.ComponentQuery.query('button[text="Notes"]', me.getView())[0];
						var editTimecardBtn = Ext.ComponentQuery.query('button[text="Edit Timecard"]', me.getView())[0];
						var deleteTimecardBtn = Ext.ComponentQuery.query('button[text="Delete Timecard"]', me.getView())[0];
						var moveCardsBtn = Ext.ComponentQuery.query('button[text="Move Cards"]', me.getView())[0];
						var changeLocationBtn = Ext.ComponentQuery.query('button[text="Change Location"]', me.getView())[0];
						var employeeBtn = Ext.ComponentQuery.query('button[text="Employee"]', me.getView())[0];
						var eorEmpBtn = Ext.ComponentQuery.query('button[text="Eor-Emp"]', me.getView())[0];
						var displayReportBtn = Ext.ComponentQuery.query('button[text="Display Reports"]', me.getView())[0];
						var pointZeroBtn = Ext.ComponentQuery.query('button[text="PointZero"]', me.getView())[0];
						var reviewBatchBtn = Ext.ComponentQuery.query('button[text="Review Batch"]', me.getView())[0];
						var tcRptBtn = Ext.ComponentQuery.query('button[text="TC Rpt"]', me.getView())[0];
						var lookupEmployeeBtn = me.lookupReference('lookupEmployeeBtn');
						var formSaveBtn = me.lookupReference('formSaveBtn');
						var batchType = Helper.getBatchType();
						
						//Manage Buttons
						notesBtn.hide(); me.lookupReference('notesBtnSep').hide();
						//newTimeCardBtn.hide(); me.lookupReference('newTimecardBtnSep').hide();
						employeeBtn.hide(); me.lookupReference('tbEmployeeBtnSep').hide();
						eorEmpBtn.hide(); me.lookupReference('tbEorEmployeeBtnSep').hide();
						matchBtn.hide(); me.lookupReference('tbMatchBtnSep').hide();
						deleteTimecardBtn.hide(); me.lookupReference('deleteTimecardBtnSep').hide();
						moveCardsBtn.hide(); me.lookupReference('moveCardsBtnSep').hide();
						changeLocationBtn.hide(); me.lookupReference('changeLocationBtnSep').hide();
						me.lookupReference('tbComputeAllBtn').hide(); me.lookupReference('tbComputeAllBtnSep').hide();
						editTimecardBtn.hide(); me.lookupReference('editTimecardBtnSep').hide();
						rejectBatchBtn.hide(); me.lookupReference('tbRejectBatchBtnSep').hide();
						reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide();
						displayReportBtn.hide(); me.lookupReference('tbDisplayReportBtnSep').hide();
						receivedByCapsBtn.hide();  me.lookupReference('tbReceivedByCapsBtnSep').hide();
						preInvoiceBtn.hide(); me.lookupReference('tbPreInvoiceBtnSep').hide();
						approveBatchBtn.hide(); me.lookupReference('tbApproveBatchBtnSep').hide();
						rejectBatchBtn.hide(); me.lookupReference('tbRejectBatchBtnSep').hide();
						calcBillingBtn.hide(); me.lookupReference('tbCalcBillingSep').hide();
						computeBatchBtn.hide(); me.lookupReference('tbComputeBatchBtnSep').hide();
						saveBtn.setDisabled(true);
						clearBtn.setDisabled(true);
						formSaveBtn.setDisabled(true);
						lookupEmployeeBtn.setDisabled(true);
						reviewBatchBtn.hide();
						
						 //Based on batchStatus
						if ((batchStatus == 'Open' || batchStatus == 'Submitted' && isEtcBatch == 0) || (batchStatus == 'InReview' && isEtcBatch == 1)) {
							newTimeCardBtn.setDisabled(false); me.lookupReference('newTimecardBtnSep').show();
							newHourCardBtn.setDisabled(false); me.lookupReference('newHourcardBtnSep').show();
							saveBtn.setDisabled(false); me.lookupReference('tbSaveBtnSep').show();
							clearBtn.setDisabled(false); me.lookupReference('tbMatchBtnSep').show();
							computeBatchBtn.setHidden(false); me.lookupReference('tbComputeBatchBtnSep').show();
							calcBillingBtn.setHidden(false); me.lookupReference('tbCalcBillingSep').show();
							approveBatchBtn.setHidden(false); me.lookupReference('tbApproveBatchBtnSep').show();
							reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide();
							if (batchStatus == 'Open') {
								receivedByCapsBtn.setHidden(false); me.lookupReference('tbReceivedByCapsBtnSep').show();
								if (!Helper.isClientUser()) {
									moveCardsBtn.show(); me.lookupReference('moveCardsBtnSep').show();
									changeLocationBtn.show(); me.lookupReference('changeLocationBtnSep').show();
								}
							} else if ((batchStatus == 'Submitted')) {
								rejectBatchBtn.setHidden(false);  me.lookupReference('tbRejectBatchBtnSep').show();
								displayReportBtn.setHidden(false); me.lookupReference('tbDisplayReportBtnSep').show();
							} else if (batchStatus == 'InReview' && isEtcBatch == 1) {
								rejectBatchBtn.show();  me.lookupReference('tbRejectBatchBtnSep').show();
								displayReportBtn.setHidden(true); me.lookupReference('tbDisplayReportBtnSep').hide();
//								reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide();
								receivedByCapsBtn.hide();  me.lookupReference('tbReceivedByCapsBtnSep').hide();
								
							}
						}
						if ((batchStatus == 'Submitted' && isEtcBatch == 1) || (batchStatus == 'Sent to GL') || 
								(batchStatus == 'Sent' || batchStatus =='Completed') || batchStatus == 'Approved' || batchStatus == 'Pre-Invoiced' || (batchStatus == 'Approved' && isEtcBatch == 1)
									|| batchStatus == 'Invoiced') {
							newHourCardBtn.setDisabled(true);
							newTimeCardBtn.show(); me.lookupReference('newTimecardBtnSep').show();
							newTimeCardBtn.setDisabled(true);
							saveBtn.setDisabled(true);
							clearBtn.setDisabled(true);
							matchBtn.show(); me.lookupReference('tbMatchBtnSep').show();
							matchBtn.setDisabled(true);
							reviewBatchBtn.show();
							reviewBatchBtn.setDisabled(false);
							formSaveBtn.setDisabled(true);
							lookupEmployeeBtn.setDisabled(true);
							if (batchStatus == 'Submitted' && isEtcBatch == 1) {
								computeBatchBtn.show(); me.lookupReference('tbComputeBatchBtnSep').show();
								computeBatchBtn.setDisabled(true);
								pointZeroBtn.setDisabled(true);
								reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide();
								receivedByCapsBtn.hide();  me.lookupReference('tbReceivedByCapsBtnSep').hide();
								
							} 
							if ((batchStatus == 'Approved' && isEtcBatch == 1)) {
								receivedByCapsBtn.hide();  me.lookupReference('tbReceivedByCapsBtnSep').hide();
							}
							if ((batchStatus == 'Sent' || batchStatus =='Completed') || batchStatus == 'Sent to GL' || batchStatus == 'Approved' || batchStatus == 'Pre-Invoiced' ||  batchStatus == 'Invoiced') {
								computeBatchBtn.hide();
								reviewBatchBtn.hide(); 
								pointZeroBtn.setDisabled(false);
								reOpenBatchBtn.show(); me.lookupReference('tbReOpenBatchBtnSep').show();
 								if (batchStatus == 'Approved') {
									preInvoiceBtn.show(); me.lookupReference('tbPreInvoiceBtnSep').show();
								}
								if (batchStatus == 'Pre-Invoiced' || batchStatus == 'Invoiced' || batchStatus == 'Sent to GL') {
									reOpenBatchBtn.hide(); me.lookupReference('tbReOpenBatchBtnSep').hide();
									receivedByCapsBtn.hide(); me.lookupReference('tbReceivedByCapsBtnSep').hide();
								}
							} else {
								computeBatchBtn.setDisabled(true);
								pointZeroBtn.setDisabled(true);
							}
						}
						
						/////-----------------change/remove
						if (/*!Helper.isProduction() && */(Helper.getLoginData().userId == "CAPSADMIN1" || Helper.getLoginData().userId == "PeterB" || Helper.getLoginData().userId == "PeterS")) {
							 me.lookupReference('tbComputeAllBtn').show();
							 me.lookupReference('tbComputeAllBtnSep').show();
						} 
						
						if (batchType == 'Accr-Payout') {
							newTimeCardBtn.setDisabled(true); me.lookupReference('newTimecardBtnSep').hide();
							newHourCardBtn.setDisabled(true); me.lookupReference('newHourcardBtnSep').hide();
							moveCardsBtn.hide(); me.lookupReference('moveCardsBtnSep').hide();
							changeLocationBtn.hide(); me.lookupReference('changeLocationBtnSep').hide();
							saveBtn.hide();
							pointZeroBtn.hide();me.lookupReference('tbPointZeroBtnSep').hide();
							tcRptBtn.hide();me.lookupReference('tbTCReportBtnSep').hide();
						} 
						
						// Based On client Type
						if (Helper.isCommercialClient() || batchType == 'EXTRAS' || Helper.isVenueClient()) {
							newTimeCardBtn.show(); me.lookupReference('newTimecardBtnSep').show();
							if (batchStatus == 'Open') {
								newTimeCardBtn.setDisabled(false);
							}
							if (!Helper.isVenueClient()) {
								pointZeroBtn.setDisabled(false); me.lookupReference('tbPointZeroBtnSep').show();
							}
						} else {
							newTimeCardBtn.setDisabled(true); me.lookupReference('newTimecardBtnSep').hide();
							deleteTimecardBtn.setDisabled(true); me.lookupReference('deleteTimecardBtnSep').hide();
							moveCardsBtn.hide(); me.lookupReference('moveCardsBtnSep').hide();
							changeLocationBtn.hide(); me.lookupReference('changeLocationBtnSep').hide();
						}
						
						if (Helper.isClientUser()) {
							moveCardsBtn.hide(); me.lookupReference('moveCardsBtnSep').hide();
							changeLocationBtn.hide(); me.lookupReference('changeLocationBtnSep').hide();
							newHourCardBtn.hide();
						}
						
						if ((batchStatus == 'Open') && (Permission.getIsMasterAdmin() || Permission.isUserAuthorized("PcWorkBatchCalc" , null))) {
							computeBatchBtn.setDisabled(false); me.lookupReference('tbComputeBatchBtnSep').show();
						} else {
							computeBatchBtn.setDisabled(true); me.lookupReference('tbComputeBatchBtnSep').hide();
						}
						
						//hide the progress window
						Ext.MessageBox.hide();
					}
				});
