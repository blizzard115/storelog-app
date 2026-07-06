require 'rails_helper'

RSpec.describe 'Stores', type: :system do
  before { driven_by :rack_test }

  let(:current_store) { create(:store, name: '現在の店舗') }
  let(:user) { create(:user, store: current_store) }

  describe '店舗作成機能の検証' do
    it '店舗設定画面から新しい売り場ノートを作成できる' do
      sign_in user
      visit store_membership_path

      click_link '新しい売り場ノートを作成する'

      expect(current_path).to eq(new_store_path)

      fill_in '店舗名', with: '新しい売り場'

      expect do
        click_button '作成する'
      end.to change(Store, :count).by(1)

      created_store = Store.find_by!(name: '新しい売り場')

      expect(current_path).to eq(posts_path)
      expect(page).to have_content('新しい売り場ノート『新しい売り場』を作成しました')
      expect(user.reload.store).to eq(created_store)

      visit store_membership_path

      expect(page).to have_content(created_store.name)
      expect(page).to have_content(created_store.store_code)
    end
  end
end
