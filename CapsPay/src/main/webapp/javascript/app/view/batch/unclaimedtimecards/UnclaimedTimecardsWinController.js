/*
 * Batch - UnclaimedTimecard Window viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.batch.unclaimedtimecards.UnclaimedTimecardsWinController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.batch-unclaimedtimecard-viewctrl',
					onUnclaimedTimecardSelection : function(view,
							selectedRecord, item, index, event) {
						if (selectedRecord != undefined) {
							this.lookupReference('unclaimedTimecardAddBtn')
									.setDisabled(false);
						}
					},
					onUnclaimedTimecardCancelBtnClick : function(btn) {
						// destroying the unclaimed timecard window
						this.getView().destroy();
					},
					onUnclaimedTimecardAddBtnClick : function(btn) {
						// write code here to add selected unclaimed timecard
						// into current batch(or timecards screen)
						var selectedCount=0;
						var grid = this.lookupReference('unclaimedTimecardListGrid');
						for(var i=o;i<grid.getSelectionModel().getSelection().length;i++){
							this.addEmployeeToBatch();
							selectedCount++;
						}
						if(selectedCount>0){
							Ext.MessageBox.show({
								title : 'Adding timecards',
								msg : selectedCount + " timecards were added successfully.",
								buttons : Ext.MessageBox.OK,
								animateTarget : btn != null ? btn.el : null,
							    fn: updateUnclaimedTimecards,
								icon : Ext.MessageBox.INFO
							});
						}
						
					},
					addEmployeeToBatch:function(){
						// write code here to add unclaimed timecard into batch
					},
					updateUnclaimedTimecards : function(btn){
						//update count of unclaimed timecard
						this.updateUnclaimedTimecardCount();
						// close other tabs except timecards screen
						this.closeOtherTabs();
						//Open timecards screen if not opened on close
						this.showScreen("Timecards","Timecards", "timecards-icon",'batch-timecard');
						// destroying the unclaimed timecard window
						this.getView().destroy();
					},
					updateUnclaimedTimecardCount: function(){
						// write code here to update count
					},
					closeOtherTabs:function(){
						// write code here to close other tabs
					}
					
				});
