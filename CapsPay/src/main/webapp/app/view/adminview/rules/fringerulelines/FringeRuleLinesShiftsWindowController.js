
Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController', {
    extend : 'Ext.app.ViewController',
    alias : 'controller.rules-fringerulelines-fringerulelinesshiftswindow-viewctrl',
   // requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow'],
    FringeRuleLinesController : null,
    welfareDaysHeaderData : null,
    deletedRecords : [],
    FringeRuleLineDetailDto : null,

    onSaveShiftsBtnClick: function (btn) {
        var me = this;
        var shiftRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getStore().data.items;
        me.FringeRuleLinesController.fringeLineDetailWelfareDaysList = [];
        var selectedFringeLine = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
        // check for duplicte partialShiftsInWeek
        var partialShiftsInWeek = [];
        var fringeLineDetailWelfareDaysList = [];
        // to save grid data
        for (var i = 0; i < shiftRecords.length; i++) {
            if (partialShiftsInWeek.indexOf(shiftRecords[i].data.totalPartialShiftsInWeek) != -1) {
                Ext.Msg.alert('Error', 'Partial shifts in week should be unique');
                return;
            }
            partialShiftsInWeek.push(shiftRecords[i].data.totalPartialShiftsInWeek);
            shiftRecords[i].data.fringeLineDetailId = selectedFringeLine.fringeLineDetailId;
            shiftRecords[i].data.isDeleted = 0;
            shiftRecords[i].data.updatedBy = Helper.getLoginUserId();
            shiftRecords[i].data.updatedDatetime = new Date();
            fringeLineDetailWelfareDaysList.push(shiftRecords[i].data);
        }
        // to save deleted records
        for (var i = 0; i < me.deletedRecords.length; i++) {
            me.deletedRecords[i].data.updatedBy = Helper.getLoginUserId();
            me.deletedRecords[i].data.updatedDatetime
            me.deletedRecords[i].data.fringeLineDetailId = me.welfareDaysHeaderData.fringeLineDetailId;
            fringeLineDetailWelfareDaysList.push(me.deletedRecords[i].data);
        }
        // need to update fringerule line grid with updated values(fullfrom, fulllupto, partialfrom, partialupto) on save.
        selectedFringeLine.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        selectedFringeLine.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        selectedFringeLine.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        selectedFringeLine.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
        var fringeRuleLineDetailDto = {};
        fringeRuleLineDetailDto.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        fringeRuleLineDetailDto.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        fringeRuleLineDetailDto.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        fringeRuleLineDetailDto.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
        fringeRuleLineDetailDto.fringeLineDetailId = me.welfareDaysHeaderData.fringeLineDetailId;
        fringeRuleLineDetailDto.fringeLineDetailWelfareDaysDto = fringeLineDetailWelfareDaysList;
        //fringeRuleLineDetailDto.push(fringeRuleLineDetailList);
        var a = '';
        Ext.Ajax.request({
            url: 'fringeRuleLinesController/saveOrUpdateWelfareDays',
            timeout: 36000,
            method: 'POST',
            jsonData: fringeRuleLineDetailDto,
            success: function (response, opts) {
                var me = this;
                me.deletedRecords.length = 0;
                Ext.MessageBox.hide();
            }, failure: function (response) {
                Ext.MessageBox.hide();
                if (response.responseText) {
                    Ext.Msg.alert('Error', response.responseText);
                }
            }
        });
        me.deletedRecords = [];
    },
    onShiftsAfterRender : function (grid) {
        var me = this;
        me.lookupReference('fullShiftDurationInHoursFrom').setValue(me.welfareDaysHeaderData.fullShiftInHoursFrom);
        me.lookupReference('fullShiftDurationInHoursUpto').setValue(me.welfareDaysHeaderData.fullShiftInHoursUpto);
        me.lookupReference('partialShiftDurationInHoursFrom').setValue(me.welfareDaysHeaderData.partialShiftInHoursFrom);
        me.lookupReference('partialShiftDurationInHoursUpto').setValue(me.welfareDaysHeaderData.partialShiftInHoursUpto);
        var gridStore = me.getStore('getFringeLineDetailWelfareDays');
        gridStore.getProxy().setExtraParam('fringeLineDetailId', me.welfareDaysHeaderData.fringeLineDetailId);
        gridStore.load(function(records, operation, success) {
            if (success) {
                if (records.length != 0) {
                    me.lookupReference('fringeRuleLinesShiftsGrid').getStore().loadData(records);
                    me.lookupReference('lastUpdatedBy').setValue(records[0].data.UpdatedUser);
                   // me.lookupReference('lastUpdatedDate').setValue(records[0].data.updatedOn);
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
        var record = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
        /*,{
            fringeLineDetailWelfareDayId : 0,
            fringeLineDetailId : me.fringeLineDetailId,
            totalPartialShiftsInWeek : 0,
            totalFringe : 0,
            isDeleted : 0,
            createdBy : Helper.getLoginUserId(),
            createdDate : new Date(),
            updatedBy : Helper.getLoginUserId(),
            updatedDate : new Date(),
        }*/
        gridStore.add(record);
    },
    onDelRowBtnClick: function (btn, rowIndex) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        var record = gridStore.getAt(rowIndex);
        var delRec = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
        Ext.apply(delRec.data, record.data);
        delRec.data.isDeleted = 1;
        me.deletedRecords.push(delRec);
        gridStore.remove(record);
    },
    onBeforeClose : function (win) {
        var me = this;
    // need to implement
    },
    onRefreshBtnClick : function (btn) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        gridStore.removeAll();
        me.onShiftsAfterRender();
    }
});
