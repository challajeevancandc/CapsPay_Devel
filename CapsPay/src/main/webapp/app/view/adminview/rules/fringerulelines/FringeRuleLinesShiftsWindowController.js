
Ext.define('CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindowController', {
    extend : 'Ext.app.ViewController',
    alias : 'controller.rules-fringerulelines-fringerulelinesshiftswindow-viewctrl',
   // requires : ['CapsPay.view.adminview.rules.fringerulelines.FringeRuleLinesShiftsWindow'],
    FringeRuleLinesController : null,
    welfareDaysHeaderData : null,
    deletedRecords : null,
    FringeRuleLineDetailDto : null,
    dataOnLoad : null,
    isForceClose : false,

    onSaveShiftsBtnClick: function (btn) {
        var me = this;
        var shiftRecords = me.lookupReference('fringeRuleLinesShiftsGrid').getStore().data.items;
        me.FringeRuleLinesController.fringeLineDetailWelfareDaysList = [];
        var selectedFringeLine = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
        // check for duplicte partialShiftsInWeek
        var partialShiftsInWeek = [];
        var fringeLineDetailWelfareDaysList = [];
        var fullShiftDurationInHoursUpto =  me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        var fullShiftDurationInHoursFrom  = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        var partialShiftDurationInHoursUpto  = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
        var partialShiftDurationInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();

        if(isNaN(fullShiftDurationInHoursUpto) || fullShiftDurationInHoursUpto == null || fullShiftDurationInHoursUpto == 0  || fullShiftDurationInHoursUpto > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Full shift duration in hours upto');
            return;
        }else if(isNaN(fullShiftDurationInHoursFrom) || fullShiftDurationInHoursFrom == null || fullShiftDurationInHoursFrom == 0  || fullShiftDurationInHoursFrom > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Full shift duration in hours upto');
            return;
        }else if(isNaN(partialShiftDurationInHoursUpto) || partialShiftDurationInHoursUpto == 0 || partialShiftDurationInHoursUpto == null || partialShiftDurationInHoursUpto > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Partial shift duration in hours upto');
            return;
        }else if(isNaN(partialShiftDurationInHoursFrom)  || partialShiftDurationInHoursFrom == null || partialShiftDurationInHoursFrom > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Partial shift duration in hours from');
            return;
        }else if((fullShiftDurationInHoursUpto < fullShiftDurationInHoursFrom)){
            Ext.Msg.alert('Error', 'Full shift duration in hours upto should be greater than full shift duration in hours from');
            return;
        } else if(partialShiftDurationInHoursUpto < partialShiftDurationInHoursFrom){
            Ext.Msg.alert('Error', 'Partial shift duration in hours upto should be greater than partial shift duration in hours from');
            return;
        }if(isNaN(fullShiftDurationInHoursUpto) || fullShiftDurationInHoursUpto == null || fullShiftDurationInHoursUpto == 0  || fullShiftDurationInHoursUpto > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Full shift duration in hours upto');
            return;
        }else if(isNaN(fullShiftDurationInHoursFrom) || fullShiftDurationInHoursFrom == null || fullShiftDurationInHoursFrom == 0  || fullShiftDurationInHoursFrom > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Full shift duration in hours from');
            return;
        }else if(isNaN(partialShiftDurationInHoursUpto) || partialShiftDurationInHoursUpto == 0 || partialShiftDurationInHoursUpto == null || partialShiftDurationInHoursUpto > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Partial shift duration in hours upto');
            return;
        }else if(isNaN(partialShiftDurationInHoursFrom)  || partialShiftDurationInHoursFrom == null || partialShiftDurationInHoursFrom > 99){
            Ext.Msg.alert('Error', 'Please enter valid data for Partial shift duration in hours from');
            return;
        }else if((fullShiftDurationInHoursUpto < fullShiftDurationInHoursFrom)){
            Ext.Msg.alert('Error', 'Full shift duration in hours upto should be greater than full shift duration in hours from');
            return;
        } else if(partialShiftDurationInHoursUpto < partialShiftDurationInHoursFrom){
            Ext.Msg.alert('Error', 'Partial shift duration in hours upto should be greater than partial shift duration in hours from');
            return;
        } else if(partialShiftDurationInHoursUpto > fullShiftDurationInHoursFrom){
            Ext.Msg.alert('Error', 'Partial shift duration in hours upto should be less than full shift duration in hours from');
            return;
        }
        for (var i = 0; i < shiftRecords.length; i++) {
            if (partialShiftsInWeek.indexOf(shiftRecords[i].data.totalPartialShiftsInWeek) != -1) {
                Ext.Msg.alert('Error', 'Partial shifts in week should be unique');
                return;
            }
            if(shiftRecords[i].data.totalPartialShiftsInWeek == 0 ){
                Ext.Msg.alert('Error', 'Partial shifts in week should be greater than 0');
                return;
            }

            partialShiftsInWeek.push(shiftRecords[i].data.totalPartialShiftsInWeek);
            shiftRecords[i].data.fringeLineDetailId = selectedFringeLine.fringeLineDetailId;
            shiftRecords[i].data.fringeLineDetailWelfareDayId = isNaN(shiftRecords[i].data.fringeLineDetailWelfareDayId) ?  0 : shiftRecords[i].data.fringeLineDetailWelfareDayId;
            shiftRecords[i].data.isDeleted = 0;
            shiftRecords[i].data.updatedBy = Helper.getLoginUserId();
            shiftRecords[i].data.updatedOn = new Date();
            fringeLineDetailWelfareDaysList.push(shiftRecords[i].data);
        }
        // to save deleted records
        if(me.deletedRecords != null){
            for (var i = 0; i < me.deletedRecords.length; i++) {
                me.deletedRecords[i].data.updatedBy = Helper.getLoginUserId();
                me.deletedRecords[i].data.updatedOn = new Date();
                me.deletedRecords[i].data.fringeLineDetailId = me.welfareDaysHeaderData.fringeLineDetailId;
                fringeLineDetailWelfareDaysList.push(me.deletedRecords[i].data);
            }
        }
        Helper.showProgressWin('Saving...', 'Please wait...');
        // need to update fringerule line grid with updated values(fullfrom, fulllupto, partialfrom, partialupto) on save.
        selectedFringeLine.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        selectedFringeLine.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        selectedFringeLine.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        selectedFringeLine.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
        selectedFringeLine.updatedBy = Helper.getLoginUserId();
        selectedFringeLine.updatedDatetime = new Date();
        var fringeRuleLineDetailDto = {};
        fringeRuleLineDetailDto.fullShiftInHoursFrom = me.lookupReference('fullShiftDurationInHoursFrom').getValue();
        fringeRuleLineDetailDto.fullShiftInHoursUpto = me.lookupReference('fullShiftDurationInHoursUpto').getValue();
        fringeRuleLineDetailDto.partialShiftInHoursFrom = me.lookupReference('partialShiftDurationInHoursFrom').getValue();
        fringeRuleLineDetailDto.partialShiftInHoursUpto = me.lookupReference('partialShiftDurationInHoursUpto').getValue();
        fringeRuleLineDetailDto.updatedBy = Helper.getLoginUserId();
        fringeRuleLineDetailDto.updatedDatetime = new Date();
        fringeRuleLineDetailDto.updateCount = selectedFringeLine.updateCount;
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
                me.onShiftsAfterRender();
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
        var selectedFringeLine = Ext.ComponentQuery.query('#fringeRuleLinesGridItemId')[0].getSelection()[0].data;
        me.welfareDaysHeaderData = {};
        me.welfareDaysHeaderData.fringeLineDetailId = selectedFringeLine.fringeLineDetailId;
        me.welfareDaysHeaderData.fullShiftInHoursFrom = selectedFringeLine.fullShiftInHoursFrom;
        me.welfareDaysHeaderData.fullShiftInHoursUpto = selectedFringeLine.fullShiftInHoursUpto;
        me.welfareDaysHeaderData.partialShiftInHoursFrom = selectedFringeLine.partialShiftInHoursFrom;
        me.welfareDaysHeaderData.partialShiftInHoursUpto = selectedFringeLine.partialShiftInHoursUpto;
        var gridStore = me.getStore('getFringeLineDetailWelfareDays');
        gridStore.getProxy().setExtraParams({
            fringeLineDetailId : me.welfareDaysHeaderData.fringeLineDetailId
        });
        gridStore.load(function (records, operation, success) {
            if (success) {
                if(records.length != 0){
                    gridStore.loadData(records);
                    me.lookupReference('fullShiftDurationInHoursFrom').setValue(records[0].data.fullShiftInHoursFrom);
                    me.lookupReference('fullShiftDurationInHoursUpto').setValue(records[0].data.fullShiftInHoursUpto);
                    me.lookupReference('partialShiftDurationInHoursFrom').setValue(records[0].data.partialShiftInHoursFrom);
                    me.lookupReference('partialShiftDurationInHoursUpto').setValue(records[0].data.partialShiftInHoursUpto);
                    me.lookupReference('lastUpdatedBy').setValue(records[0].data.updatedUser);
                    me.lookupReference('updateDatetime').setValue(records[0].data.updatedOn);
                    me.dataOnLoad = [];
                    records.forEach(function (record) {
                        var tempRec = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
                        Ext.apply(tempRec.data, record.data);
                        me.dataOnLoad.push(tempRec);
                    });
                    me.dataOnLoad.fullShiftInHoursFrom = records[0].data.fullShiftInHoursFrom;
                    me.dataOnLoad.fullShiftInHoursUpto = records[0].data.fullShiftInHoursUpto;
                    me.dataOnLoad.partialShiftInHoursFrom = records[0].data.partialShiftInHoursFrom;
                    me.dataOnLoad.partialShiftInHoursUpto = records[0].data.partialShiftInHoursUpto;
                    records.length > 6 ? me.lookupReference('addRowBtn').setDisabled(true) : me.lookupReference('addRowBtn').enable();
                }else{
                    me.dataOnLoad = [];
                    var record = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
                    record.data.fringeLineDetailWelfareDayId = 0;
                    gridStore.add(record);
                }
            }
        })
    },
    onAddRowBtnClick : function (btn) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        if (gridStore.data.length < 7) {
                var record = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
                record.data.fringeLineDetailWelfareDayId = 0;
                gridStore.add(record);
            gridStore.data.length == 7 ? me.lookupReference('addRowBtn').setDisabled(true) : me.lookupReference('addRowBtn').enable();
        }else {
            me.lookupReference('addRowBtn').setDisabled(true);
        }
        gridStore.data.length > 0? me.lookupReference('saveShiftsBtn').enable() : me.lookupReference('saveShiftsBtn').disable();
    },
    onDelRowBtnClick: function (btn, rowIndex) {
        var me = this;
        me.deletedRecords = me.deletedRecords || [];
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        var record = gridStore.getAt(rowIndex);
        if(record.data.fringeLineDetailId != undefined && record.data.fringeLineDetailId !=0){
            var delRec = Ext.create('CapsPay.model.rules.FringeLineDetailWelfareDays');
            Ext.apply(delRec.data, record.data);
            delRec.data.isDeleted = 1;
            me.deletedRecords.push(delRec);
        }
        gridStore.remove(record);
        switch (gridStore.data.length) {
            case 0:
                me.lookupReference('addRowBtn').enable();
                me.lookupReference('saveShiftsBtn').disable();
                break;
            case 7:
                me.lookupReference('addRowBtn').enable();
                break;
            default:
                me.lookupReference('addRowBtn').setDisabled(false);
        }
    },
    onBeforeClose : function (win) {
        var me = this;
        if(me.isForceClose != undefined && me.isForceClose){
            return true;
        }else{
            var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
            if(me.isHasUnsavedData()){
                Ext.Msg.confirm('Confirm', 'Do you want to close without saving the changes?', function (btn) {
                    if (btn == 'yes') {
                        me.isForceClose = true;
                        win.close();
                    }
                });
                return false;
            } else {
                return true;
            }
        }

    },
    onRefreshBtnClick : function (btn) {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        gridStore.removeAll();
        me.onShiftsAfterRender();
    },
    isHasUnsavedData : function () {
        var me = this;
        var gridStore = me.lookupReference('fringeRuleLinesShiftsGrid').getStore();
        var gridData = gridStore.data.items;
        var isUnsavedData = false;
        if(me.dataOnLoad.fullShiftInHoursFrom != me.lookupReference('fullShiftDurationInHoursFrom').getValue() || me.dataOnLoad.fullShiftInHoursUpto != me.lookupReference('fullShiftDurationInHoursUpto').getValue() ||
        me.dataOnLoad.partialShiftInHoursFrom != me.lookupReference('partialShiftDurationInHoursFrom').getValue() || me.dataOnLoad.partialShiftInHoursUpto != me.lookupReference('partialShiftDurationInHoursUpto').getValue()){
            return true;
        }
        for (var i = 0; i < gridData.length; i++) {
            if (gridData[i].data.fringeLineDetailWelfareDayId == 0) {
                return true;
                break;
            }
            if (!Ext.Object.equals(gridData[i].data, me.dataOnLoad[i].data)) {
                return true;
                break;
            }
        }
    }
});
