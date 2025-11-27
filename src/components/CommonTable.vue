<template>
  <div class="common-table">
    <div class="table-header">
      <slot name="header">
        <h3>{{ title }}</h3>
      </slot>
      <div class="header-actions">
        <slot name="actions"></slot>
      </div>
    </div>
    
    <el-table 
      :data="tableData" 
      v-loading="loading"
      stripe
      border
      style="width: 100%">
      <el-table-column 
        v-for="column in columns" 
        :key="column.prop"
        :prop="column.prop" 
        :label="column.label" 
        :width="column.width"
        :formatter="column.formatter">
      </el-table-column>
      
      <el-table-column 
        v-if="showActions" 
        label="操作" 
        :width="actionWidth">
        <template #default="scope">
          <slot name="actions" :row="scope.row"></slot>
        </template>
      </el-table-column>
    </el-table>
    
    <div class="pagination" v-if="showPagination">
      <el-pagination
        v-model:current-page="currentPage"
        v-model:page-size="pageSize"
        :page-sizes="[10, 20, 50, 100]"
        :total="total"
        layout="total, sizes, prev, pager, next, jumper"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
      />
    </div>
  </div>
</template>

<script setup>
import { ref, watch } from 'vue'

const props = defineProps({
  title: String,
  tableData: {
    type: Array,
    default: () => []
  },
  columns: {
    type: Array,
    default: () => []
  },
  loading: {
    type: Boolean,
    default: false
  },
  showActions: {
    type: Boolean,
    default: true
  },
  actionWidth: {
    type: [String, Number],
    default: 200
  },
  showPagination: {
    type: Boolean,
    default: true
  },
  total: {
    type: Number,
    default: 0
  }
})

const emit = defineEmits(['page-change', 'size-change'])

const currentPage = ref(1)
const pageSize = ref(10)

const handleSizeChange = (size) => {
  pageSize.value = size
  emit('size-change', { page: currentPage.value, size })
}

const handleCurrentChange = (page) => {
  currentPage.value = page
  emit('page-change', { page, size: pageSize.value })
}

watch(() => props.total, () => {
  if (currentPage.value > 1 && props.total <= (currentPage.value - 1) * pageSize.value) {
    currentPage.value = Math.max(1, Math.ceil(props.total / pageSize.value))
  }
})
</script>

<style scoped>
.common-table {
  background: #fff;
  border-radius: 8px;
  padding: 20px;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
}

.table-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.table-header h3 {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
}

.header-actions {
  display: flex;
  gap: 10px;
}

.pagination {
  margin-top: 20px;
  display: flex;
  justify-content: flex-end;
}
</style>