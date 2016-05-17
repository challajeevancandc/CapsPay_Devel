/**
 * Batch - Move Timecard window view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.MoveTimecardWin',
				{
					extend : 'Ext.window.Window',
					requires : [
							'CapsPay.view.mainview.batch.timecards.PopupWinController',
							'CapsPay.view.mainview.batch.timecards.MoveTimecardWinModel' ],
					controller : 'batch-popupwin-viewctrl',
					viewModel : {
						type : 'batch-movetimecardwin-viewmodel'
					},
					modal : true,
					autoShow : true,
					width : 400,
					height : 250,
					title : 'Move Timecards',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					items : [ {
						xtype : 'form',
						border : false,
						reference : 'moveTimecardWinForm',
						bodyPadding : 5,
						defaults : {
							labelSeparator : '',
							margin : '10 0 10 0'
						},
						items : [
								{
									xtype : 'label',
									text : 'You have selected 1 card to move to another batch',
									reference : 'dspNoOfSelectedTimecard'
								},
								{
									xtype : 'combo',
									selectOnFocus : true,
									fieldLabel : 'Target batch',
									valueField : 'batchId',
									displayField : 'batchId',
									queryMode : 'local',
									anchor : '90%',
									listConfig : {
										minWidth : 300
									},
									bind : {
										store : '{targetedBatchList}'
									},
									name : 'batchId',
									reference : 'targetBatchCombo'
								},
								{
									xtype : 'label',
									text : 'The drop-down list shows open batches in this project with batch-type = Crew',
									reference : 'dspBatchTypeOfTimecard'
								},
								{
									xtype : 'fieldcontainer',
									layout : 'hbox',
									items : [ {
										xtype : 'tbfill'
									}, {
										xtype : 'button',
										text : 'Move',
										handler : 'onMoveBtnClick'
									}, {
										xtype : 'button',
										text : 'Cancel',
										margin : '0 0 0 20',
										handler : 'onCancelBtnClick'
									} ]
								},
								{
									xtype : 'label',
									text : "When you click 'Move', the selected cards will be moved to the selected batch"
								} ]
					}

					]
				});