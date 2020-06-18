/**
 * Main -> EOR - Invoice form view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.invoicing.adjustdeductions.AdjustDeductionsForm', {
	extend : 'Ext.form.Panel',
	xtype : 'main-eor-adjustdeductionsform',
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		margin : '0 0 0 10'
	},
	items : [{
		xtype : 'grid',
		reference : 'adjustDeductionTaxNoteGrid',
		modelName : 'CapsPay.model.common.Notes',
		margin : '10 0 0 0',
		height : 100,
		border : true,
		autoScroll : true,
		columns : [{
			text : 'Comment',
			dataIndex : 'note',
			flex : 1,
			minWidth : 350
		}, {
			text : 'By',
			dataIndex : 'userId',
			minWidth : 120
		}, {
			text : 'Date',
			dataIndex : 'updateDatetime',
			minWidth : 120
		}],
		bind : {
			store : '{adujustDeductionTaxesNoteList}'
		},
		flex : 1,
		split : true,
		listeners : {
			itemclick : 'onAdjustDeductionTaxesNoteSelection'
		}
	}, {
		xtype : 'form',
		border : false,
		reference : 'adjustDeductionTaxesNoteForm',
		url : 'noteController/saveOrUpdateNote',
		items : [{
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'center'
			},
			items : [{
				xtype : 'button',
				text : 'Add / Update',
				handler : 'onAddUpdateAdjustDeductionTaxesNoteBtnClick'
			}, {
				xtype : 'button',
				text : 'Clear',
				margin : '0 0 0 10',
				handler : 'onClearAdjustDeductionTaxesBtnClick'
			}, {
				xtype : 'button',
				text : 'Delete',
				margin : '0 0 0 10',
				disabled : true,
				reference : 'deleteAdjustDeductionTaxesNote',
				handler : 'onDeleteAdjustDeductionTaxesNoteBtnClick'
			}]
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Note Id',
			name : 'textId',
			width : '80%'
		}, {
			xtype : 'hiddenfield',
			fieldLabel : 'Update Count',
			name : 'updateCount',
			width : '80%'
		}, {
			xtype : 'customtextarea',
			fieldLabel : 'Note',
			labelAlign : 'top',
			width : '60%',
			height : '20',
			name : 'note'
		}, {
			xtype : 'container',
			layout : 'hbox',
			padding : '5 5 0 0',
			items : [{
				xtype : 'displayfield',
				fieldLabel : 'Updated Userid',
				name : 'userId'
			}, {
				xtype : 'tbspacer',
				width : 90
			}, {
				xtype : 'displayfield',
				fieldLabel : 'Update Date',
				name : 'updateDatetime'
			}]
		}]
	}]
});