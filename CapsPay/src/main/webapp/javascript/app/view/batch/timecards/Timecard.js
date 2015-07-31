/**
 * Batch - Timecards detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.batch.timecards.Timecard', {
	extend : 'Ext.container.Container',
	xtype : 'batch-timecard',
	title : 'Timecards',
	requires : [ 'Ext.container.Container',
			'CapsPay.view.batch.timecards.TimecardController',
			'CapsPay.view.batch.timecards.TimecardModel',
			'CapsPay.view.batch.timecards.TimecardForm',
			'CapsPay.view.common.CustomGrid' ],
	controller : 'batch-timecard-viewctrl',
	viewModel : {
		type : 'batch-timecard-viewmodel'
	},
	// added property to get the grid object and form dynamically
	gridReference : 'timecardGrid',
	formReference : 'timecardForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'center',
		xtype : 'customgrid',
		titleText:'Status',
		dockedItems:[
		             {
		            	 xtype:'toolbar',
		            	 enableOverflow:true,
		            	 dock:'top',
		            	 defaults:{
		            		 xtype:'displayfield',
		            		 labelSeparator:'',
		            		 labelAlign:'top',
		            		 margin:'0 0 0 20'
		            	 },
		            	 items : [ {
		            		 	xtype:'checkbox',
		            			fieldLabel : 'Notes',
		            			reference:'cbNotes'
		            		}, {
		            			xtype:'checkbox',
		            			fieldLabel : 'Flagged',
		            			reference : 'cbFlagged'
		            		}, {
		            			xtype:'checkbox',
		            			fieldLabel : 'Errors',
		            			reference : 'cbErrors'
		            		}, {
		            			xtype : 'fieldcontainer',
		            			layout : 'vbox',
		            			fieldLabel : 'dummy',
		            			labelStyle : 'visibility:hidden;',
		            			items : [ {
		            				xtype : 'button',
		            				text : 'Search',
		            				reference : 'btnSearch',
		            				handler : 'onSearchBtnClick'
		            			} ]
		            		}, 
		            		{
		            			fieldLabel : 'Timecards',
		            			reference:'dspTimecards'
		            		}, 
		            		{
		            			fieldLabel : 'Flagged',
		            			reference:'dspFlagged'
		            		}, 
		            		{
		            			fieldLabel : 'Errors',
		            			reference:'dspErrors'
		            		},
		            		{
		            			fieldLabel : 'Total Gross',
		            			reference:'dspTotalGross'
		            		}, 
		            		{
		            			fieldLabel : 'Total Estimated',
		            			reference:'dspTotalEstimated'
		            		}, 
		            		{
		            			fieldLabel : 'Due Date',
		            			reference:'dspDueDate'
		            		}, 
		            		{
		            			fieldLabel : 'Created Date',
		            			reference:'dspCreatedDate'
		            		} ]
		             }
		             
		             ],
		enablePaging : {
			storeName : '{timecardList}',
			buttons : [{
				xtype:'button',
				text:'New Timecard',
				iconCls:'addTimecard-icon',
				handler:'onNewTimecardBtnClick',
				reference :'newTimecardBtn'
			},
			{
				xtype:'tbseparator',
				reference :'newTimecardBtnSep'
			},
			{
				xtype:'button',
				text:'New Hour Card',
				iconCls:'addTimecard-icon',
				handler:'onNewHourcardBtnClick',
				reference :'newHourcardBtn'
			},
			{
				xtype:'tbseparator',
				reference :'newHourcardBtnSep'
			},
			{
				xtype:'button',
				text:'Edit Timecard',
				iconCls:'editTimecard-icon',
				handler:'onEditTimecardBtnClick',
				reference :'editTimecardBtn'
			},
			{
				xtype:'tbseparator',
				reference :'editTimecardBtnSep'
			},
			{
				xtype:'button',
				text:'Delete Timecard',
				iconCls:'deleteTimecard-icon',
				handler:'onDeleteTimecardBtnClick',
				reference :'deleteTimecardBtn'
			},
			{
				xtype:'tbseparator',
				reference :'deleteTimecardBtnSep'
			},
			{
				xtype:'button',
				text:'Notes',
				iconCls:'note-icon',
				handler:'onNotesBtnClick',
				reference :'notesBtn'
			},
			{
				xtype:'tbseparator',
				reference :'notesBtnSep'
			},
			{
				xtype:'button',
				text:'Move Cards',
				handler:'onMoveCardsBtnClick',
				reference :'moveCardsBtn'
			},
			{
				xtype:'tbseparator',
				reference :'moveCardsBtnSep'
			},
			{
				xtype:'button',
				text:'Change Location',
				handler:'onChangeLocationBtnClick',
				reference :'changeLocationBtn'
			},
			{
				xtype:'tbseparator',
				reference :'changeLocationBtnSep'
			}
			]
		},
		reference : 'timecardGrid',
		columns : [ {
			xtype : 'rownumberer'
		}, {
			text : 'IdPay Card',
			minWidth : 100,
			hidden : true,
			dataIndex : 'idPayCard'
		}, {
			text : 'IdBatch',
			minWidth : 150,
			hidden : true,
			dataIndex : 'idBatch'
		}, {
			text : 'IdProject Employee',
			minWidth : 150,
			hidden : true,
			dataIndex : 'idProjectEmployee'
		}, {
			text : 'IdOccupation',
			minWidth : 150,
			hidden : true,
			dataIndex : 'idOccupation'
		}, {
			text : 'IdTimecard Header',
			minWidth : 120,
			hidden : true,
			dataIndex : 'idTimecardHeader'
		}, {
			text : 'IdEorEmployee',
			minWidth : 120,
			hidden : true,
			dataIndex : 'idEorEmployee'
		}, {
			text : 'Update Count',
			minWidth : 100,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'Last Name',
			minWidth : 100,
			flex : 1,
			dataIndex : 'lastName'
		}, {
			text : 'First Name',
			minWidth : 100,
			flex : 1,
			dataIndex : 'firstName'
		}, {
			text : 'EID',
			minWidth : 100,
			dataIndex : 'eid'
		}, {
			text : 'Pay Freq',
			minWidth : 100,
			hidden : true,
			dataIndex : 'payFreq'
		}, {
			text : 'Work Period',
			minWidth : 100,
			hidden : true,
			dataIndex : 'workPeriod'
		}, {
			text : 'Start of Week',
			minWidth : 100,
			dataIndex : 'startOfWeek'
		}, {
			text : 'Occ Code',
			minWidth : 100,
			dataIndex : 'occCode'
		}, {
			text : 'Job Title',
			minWidth : 150,
			dataIndex : 'jobTitle'
		}, {
			text : 'Total Gross',
			minWidth : 150,
			align : 'right',
			dataIndex : 'totalGross'
		}, {
			text : 'Estimated Gross',
			minWidth : 150,
			align : 'right',
			dataIndex : 'estimatedGross'
		}, {
			text : 'Timecard Type',
			minWidth : 120,
			hidden : true,
			dataIndex : 'timecardType'
		}, {
			text : 'Notes',
			minWidth : 120,
			flex : 1,
			dataIndex : 'notes'
		}, {
			text : 'Check Memo',
			minWidth : 100,
			hidden : true,
			dataIndex : 'checkMemo'
		}, {
			text : 'Prev Timecard Type',
			minWidth : 150,
			hidden : true,
			dataIndex : 'prevTimecardType'
		}, {
			text : 'Adjusted From',
			minWidth : 120,
			hidden : true,
			dataIndex : 'adjustedFrom'
		}, {
			text : 'Adjusted To',
			minWidth : 120,
			hidden : true,
			dataIndex : 'adjustedTo'
		}, {
			text : 'Adjustment',
			minWidth : 100,
			hidden : true,
			dataIndex : 'adjustment'
		}, {
			text : 'Void Type',
			minWidth : 120,
			hidden : true,
			dataIndex : 'voidType'
		} ],
		bind : {
			store : '{timecardList}'
		},
		flex : 4
	}, {
		xtype : 'batch-timecardform',
		region : 'south',
		url : '',
		flex : 1,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		maxHeight : 105,
		/*isRefreshBtn : false,
		isDeleteBtn : false,*/
		reference : 'timecardForm'
	}

	]
});