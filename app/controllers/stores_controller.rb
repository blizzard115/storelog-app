require 'securerandom'

class StoresController < ApplicationController
  before_action :authenticate_user!

  def new
    @store = Store.new
  end

  def create
    @store = Store.new(store_params)
    @store.store_code = generate_unique_store_code

    ActiveRecord::Base.transaction do
      @store.save!
      current_user.update!(store: @store)
    end

    redirect_to posts_path, notice: "新しい売り場ノート『#{@store.name}』を作成しました"
  rescue ActiveRecord::RecordInvalid
    flash.now[:alert] = '売り場ノートの作成に失敗しました'
    render :new, status: :unprocessable_content
  end

  private

  def store_params
    params.require(:store).permit(:name)
  end

  def generate_unique_store_code
    loop do
      code = SecureRandom.alphanumeric(10).upcase
      return code unless Store.exists?(store_code: code)
    end
  end
end
