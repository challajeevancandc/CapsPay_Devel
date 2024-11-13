/**
 * Admin's setup - cost code search view controller
 *
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController', {
    extend : 'Ext.app.ViewController',
    alias : 'controller.rules-fringerulelinesShifts-viewctrl',
    requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow'],
    FringeRuleLinesController : null,
    fringeLineId : null,
    effectiveDate : null,

    onSaveShiftsBtnClick : function (btn) {
        var me = this;
        var shiftRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getStore().data.items;
        me.FringeRuleLinesController.fringeLineDetailWelfareDaysList = [];
        for(var i=0;i<shiftRecords.length;i++){
            shiftRecords[i].data.fringeLineDetailId = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data.fringeLineDetailId;
            shiftRecords[i].data.isDeleted = 0;
            shiftRecords[i].data.updatedBy = Helper.getLoginUserId();
            shiftRecords[i].data.updatedDatetime = new Date();
            me.FringeRuleLinesController.fringeLineDetailWelfareDaysList.push(shiftRecords[i].data);
        }
        me.FringeRuleLinesController.welfareDaysHeaderData = {};
        me.FringeRuleLinesController.welfareDaysHeaderData.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        me.FringeRuleLinesController.welfareDaysHeaderData.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
    },
    onShiftsAfterRender : function (grid) {
        var me = this;
        var firngeGirdItem = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
        var welfareDaysStore = me.getStore('getFringeLineDetailWelfareDays');
        if (me.effectiveDate == null) {
            paramsObject = {
                'fringeLineId' : me.fringeLineId
            };
        } else {
            paramsObject = {
                'fringeLineId' : me.fringeLineId,
                'effectiveDate' : me.effectiveDate
            };
        }
        Helper.getStoreObject('fringeRuleLinesController/getFringeRuleLineDetails', 'CapsPay.model.rules.FringeRuleLineDetail', {
            'fringeLineId' : me.fringeLineId
        }, false).load(function(records, operation, success) {
            if (success) {
                if (records.length > 0) {
                    me.lookupReference('fullShiftDurationInHoursFrom').setValue(records[0].data.fullShiftInHoursFrom);
                    me.lookupReference('fullShiftDurationInHoursUpto').setValue(records[0].data.fullShiftInHoursUpto);
                    me.lookupReference('partialShiftDurationInHoursFrom').setValue(records[0].data.partialShiftInHoursFrom);
                    me.lookupReference('partialShiftDurationInHoursUpto').setValue(records[0].data.partialShiftInHoursUpto);
                }
            }
        });

        var gridStore = me.getStore('getFringeLineDetailWelfareDays');
        gridStore.getProxy().setExtraParam('fringeLineDetailId', firngeGirdItem.fringeLineDetailId);
        gridStore.load(function(records, operation, success) {
            if (success) {
                if (records.length != 0) {
                    me.lookupReference('fringeRuleLinesShiftsGrid').getStore().loadData(records);
                }else{
                    me.lookupReference('fringeRuleLinesShiftsGrid').getStore().add(Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays'));
                }
            } else {
                Ext.Msg.alert('Error', 'Error while fetching welfare days');
            }
        });
    },
    onAddRowBtnClick : function (btn) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        // grid length should not be more than 7  records.
        var record = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays',{
            fringeLineDetailWelfareDayId : 0,
            fringeLineDetailId : me.fringeLineDetailId,
            totalPartialShiftsInWeek : 0,
            totalFringe : 0,
            isDeleted : 0,
            createdBy : Helper.getLoginUserId(),
            createdDate : new Date(),
            updatedBy : Helper.getLoginUserId(),
            updatedDate : new Date(),
        });
        gridStore.add(record);
    },
    onClrBtnClick : function (btn) {
        var me = this;
        var selectedRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getSelectionModel().getSelection();
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        for(var i=0;i<selectedRecords.length;i++){
            if(selectedRecords[i].data.fringeLineDetailWelfareDayId!= 0){
                var index = gridStore.indexOf(selectedRecords[i]);
                gridStore.data.getAt(index).set('totalFringe', 0);
                gridStore.data.getAt(index).set('isDeleted', 1);
                gridStore.data.getAt(index).set('partialShiftsInWeek', 0);
            }else{
                gridStore.remove(selectedRecords[i]);
            }

        }

    }
});
