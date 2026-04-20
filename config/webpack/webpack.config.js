const { generateWebpackConfig, merge } = require('shakapacker')
const path = require('path')

const options = {
  resolve: {
    extensions: ['.css', '.scss']
  },
  module: {
    rules: [
      {
        test: /\.s[ac]ss$/i,
        use: [
          {
            loader: 'sass-loader',
            options: {
              sassOptions: {
                loadPaths: [path.resolve(__dirname, '../../node_modules')]
              }
            }
          }
        ]
      }
    ]
  }
}

module.exports = merge({}, generateWebpackConfig(), options)