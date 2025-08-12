import { supabase } from '@/lib/supabase'
import { Memo, MemoFormData } from '@/types/memo'

export class MemoService {
  // 모든 메모 가져오기
  static async getMemos(): Promise<Memo[]> {
    try {
      const { data, error } = await supabase
        .from('memos')
        .select('*')
        .order('updated_at', { ascending: false })

      if (error) {
        console.error('Error fetching memos:', error)
        throw error
      }

      return data?.map(memo => ({
        id: memo.id,
        title: memo.title,
        content: memo.content,
        category: memo.category,
        tags: memo.tags || [],
        createdAt: memo.created_at,
        updatedAt: memo.updated_at,
      })) || []
    } catch (error) {
      console.error('Failed to fetch memos:', error)
      throw error
    }
  }

  // 메모 생성
  static async createMemo(formData: MemoFormData): Promise<Memo> {
    try {
      const { data, error } = await supabase
        .from('memos')
        .insert([
          {
            title: formData.title,
            content: formData.content,
            category: formData.category,
            tags: formData.tags,
          },
        ])
        .select()
        .single()

      if (error) {
        console.error('Error creating memo:', error)
        throw error
      }

      return {
        id: data.id,
        title: data.title,
        content: data.content,
        category: data.category,
        tags: data.tags || [],
        createdAt: data.created_at,
        updatedAt: data.updated_at,
      }
    } catch (error) {
      console.error('Failed to create memo:', error)
      throw error
    }
  }

  // 메모 업데이트
  static async updateMemo(id: string, formData: MemoFormData): Promise<Memo> {
    try {
      const { data, error } = await supabase
        .from('memos')
        .update({
          title: formData.title,
          content: formData.content,
          category: formData.category,
          tags: formData.tags,
        })
        .eq('id', id)
        .select()
        .single()

      if (error) {
        console.error('Error updating memo:', error)
        throw error
      }

      return {
        id: data.id,
        title: data.title,
        content: data.content,
        category: data.category,
        tags: data.tags || [],
        createdAt: data.created_at,
        updatedAt: data.updated_at,
      }
    } catch (error) {
      console.error('Failed to update memo:', error)
      throw error
    }
  }

  // 메모 삭제
  static async deleteMemo(id: string): Promise<void> {
    try {
      const { error } = await supabase
        .from('memos')
        .delete()
        .eq('id', id)

      if (error) {
        console.error('Error deleting memo:', error)
        throw error
      }
    } catch (error) {
      console.error('Failed to delete memo:', error)
      throw error
    }
  }

  // 특정 메모 가져오기
  static async getMemoById(id: string): Promise<Memo | null> {
    try {
      const { data, error } = await supabase
        .from('memos')
        .select('*')
        .eq('id', id)
        .single()

      if (error) {
        if (error.code === 'PGRST116') {
          // No rows returned
          return null
        }
        console.error('Error fetching memo:', error)
        throw error
      }

      return {
        id: data.id,
        title: data.title,
        content: data.content,
        category: data.category,
        tags: data.tags || [],
        createdAt: data.created_at,
        updatedAt: data.updated_at,
      }
    } catch (error) {
      console.error('Failed to fetch memo:', error)
      throw error
    }
  }

  // 메모 검색
  static async searchMemos(query: string, category?: string): Promise<Memo[]> {
    try {
      let supabaseQuery = supabase
        .from('memos')
        .select('*')
        .order('updated_at', { ascending: false })

      // 카테고리 필터링
      if (category && category !== 'all') {
        supabaseQuery = supabaseQuery.eq('category', category)
      }

      // 검색 쿼리 적용
      if (query.trim()) {
        supabaseQuery = supabaseQuery.or(
          `title.ilike.%${query}%,content.ilike.%${query}%`
        )
      }

      const { data, error } = await supabaseQuery

      if (error) {
        console.error('Error searching memos:', error)
        throw error
      }

      return data?.map(memo => ({
        id: memo.id,
        title: memo.title,
        content: memo.content,
        category: memo.category,
        tags: memo.tags || [],
        createdAt: memo.created_at,
        updatedAt: memo.updated_at,
      })) || []
    } catch (error) {
      console.error('Failed to search memos:', error)
      throw error
    }
  }

  // 모든 메모 삭제 (개발/테스트용)
  static async clearAllMemos(): Promise<void> {
    try {
      const { error } = await supabase
        .from('memos')
        .delete()
        .neq('id', '00000000-0000-0000-0000-000000000000') // 모든 행 삭제

      if (error) {
        console.error('Error clearing all memos:', error)
        throw error
      }
    } catch (error) {
      console.error('Failed to clear all memos:', error)
      throw error
    }
  }
}