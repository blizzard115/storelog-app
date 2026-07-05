require 'rails_helper'

RSpec.describe 'Stores', type: :request do
  let(:current_store) { create(:store, name: '現在の店舗') }
  let(:user) { create(:user, store: current_store) }

  describe 'GET /stores/new' do
    context 'ログインしていない場合' do
      it '店舗作成画面にアクセスできない' do
        get new_store_path

        expect(response).to redirect_to(new_user_session_path)
      end
    end

    context 'ログインしている場合' do
      before { sign_in user }

      it '店舗作成画面を表示できる' do
        get new_store_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include('新しい売り場ノートを作成')
      end
    end
  end

  describe 'POST /stores' do
    before { sign_in user }

    context '店舗名が入力されている場合' do
      it 'Storeを作成できる' do
        expect do
          post stores_path, params: {
            store: { name: '新しい店舗' }
          }
        end.to change(Store, :count).by(1)
      end

      it '作成されたStoreにstore_codeが自動設定される' do
        post stores_path, params: {
          store: { name: '店舗コード確認用店舗' }
        }

        created_store = Store.find_by!(name: '店舗コード確認用店舗')

        expect(created_store.store_code).to be_present
      end

      it '既存Storeと重複しないstore_codeを設定する' do
        allow(SecureRandom).to receive(:alphanumeric)
          .with(10)
          .and_return(current_store.store_code.downcase, 'UNIQUECODE')

        post stores_path, params: {
          store: { name: '重複確認用店舗' }
        }

        created_store = Store.find_by!(name: '重複確認用店舗')

        expect(created_store.store_code).to eq('UNIQUECODE')
      end

      it '作成後、ログインユーザーの所属店舗が作成したStoreに変わる' do
        expect do
          post stores_path, params: {
            store: { name: '所属変更先店舗' }
          }
        end.to change { user.reload.store.name }.from(current_store.name).to('所属変更先店舗')
      end

      it '作成後、投稿一覧へリダイレクトされる' do
        post stores_path, params: {
          store: { name: 'リダイレクト確認用店舗' }
        }

        expect(response).to redirect_to(posts_path)
      end

      it '店舗作成後も過去のPostのstore_idは変わらない' do
        past_post = create(:post, user: user, store: current_store)

        post stores_path, params: {
          store: { name: '過去投稿確認用店舗' }
        }

        expect(past_post.reload.store_id).to eq(current_store.id)
      end
    end

    context '店舗名が空の場合' do
      it 'Storeを作成せず、所属店舗も変わらない' do
        expect do
          post stores_path, params: {
            store: { name: '' }
          }
        end.not_to change(Store, :count)

        expect(user.reload.store_id).to eq(current_store.id)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
