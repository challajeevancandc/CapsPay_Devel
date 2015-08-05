/**
 * Batch - UnclaimedTimecard Win viewmodel
 * 
 * @author kshahu
 */
Ext.define('CapsPay.view.mainview.batch.unclaimedtimecards.UnclaimedTimecardsWinModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.batch.Timecard' ],
					alias : 'viewmodel.batch-unclaimedtimecard-viewmodel',
					stores : {
						/* UnclaimedTimecard store declaration */
						currentBatchUnclaimedTimecardList : {
							model : 'CapsPay.model.batch.Timecard',
							autoDestroy : true,
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'unclaimedTimecardController/getUnclaimedTimecardListOfCurrentBatch',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}
				});